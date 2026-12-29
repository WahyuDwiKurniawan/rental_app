import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:uuid/uuid.dart';

import '../core/app_exceptions.dart';
import '../data/rental_local_storage.dart';
import '../data/rental_remote_source.dart';
import '../models/car.dart';
import '../models/customer.dart';
import '../models/pending_op.dart';
import '../models/rental.dart';
import '../models/rental_record.dart';
import '../models/rental_status.dart';
import 'auth_service.dart';

/// Pemegang data aplikasi. Layar hanya membaca dari sini. Setiap perubahan langsung berlaku di perangkat dan disimpan lokal (offline-first), lalu dikirim ke server lewat antrean ketika jaringan tersedia.
class RentalStore extends ChangeNotifier with WidgetsBindingObserver {
  final AuthService _auth;
  final RentalRemoteSource _remote;
  final RentalLocalStorage _local;
  final Duration retryDelay;

  final List<Car> _cars = [
    Car(id: 'C01', brand: 'Toyota', model: 'Avanza', year: 2022, dailyRate: 350000),
    Car(id: 'C02', brand: 'Honda', model: 'Brio', year: 2021, dailyRate: 300000),
    Car(id: 'C03', brand: 'Daihatsu', model: 'Xenia', year: 2023, dailyRate: 330000),
  ];

  List<RentalRecord> _records = [];
  List<Rental> _rentals = [];

  /// Antrean perubahan yang belum terkirim: satu entri per id sewa, yang terbaru menggantikan yang lama.
  final Map<String, PendingOp> _pending = {};

  String? _userId;
  bool _loading = false;
  bool _syncing = false;
  bool _syncAgain = false;
  AppException? _lastError;
  Timer? _retryTimer;

    RentalStore({
    required this._auth,
    required this._remote,
    required this._local,
    this.retryDelay = const Duration(seconds: 15),
  }) {
    _auth.addListener(_onAuthChanged);
    WidgetsBinding.instance.addObserver(this);
    _onAuthChanged();
  }

  //  Data yang dibaca layar 

  List<Car> get cars => List.unmodifiable(_cars);
  List<Rental> get rentals => List.unmodifiable(_rentals);
  bool get isLoading => _loading;
  bool get isSyncing => _syncing;
  AppException? get lastError => _lastError;
  int get pendingCount => _pending.length;
  bool isPending(String rentalId) => _pending.containsKey(rentalId);

  int get availableCount => _cars.where((c) => c.isAvailable).length;
  int get activeRentalCount =>
      _rentals.where((r) => r.status == RentalStatus.active).length;

  Rental? activeRentalFor(Car car) {
    for (final r in _rentals) {
      if (r.car == car && r.status == RentalStatus.active) return r;
    }
    return null;
  }

  //  Perubahan dari layar 

  /// Melempar [RentalException] atau [ArgumentError] bila data tidak valid.
  Rental createRental({
    required String customerName,
    required Car car,
    required int durationDays,
  }) {
    final id = const Uuid().v4();
    // Membangun objek domain lebih dulu supaya aturan bisnis di model (mobil tersedia, durasi positif, nama terisi) tetap dijalankan.
    final rental = Rental(
      id: id,
      customer: Customer(id: id, name: customerName.trim()),
      car: car,
      durationDays: durationDays,
    );
    final record = RentalRecord(
      id: id,
      customerName: rental.customer.name,
      carId: car.id,
      durationDays: durationDays,
      status: 'active',
      createdAt: DateTime.now(),
    );
    _records.add(record);
    _pending[id] = PendingOp.upsert(record);
    _afterLocalChange();
    return _rentals.firstWhere((r) => r.id == id);
  }

  void completeRental(Rental rental) {
    rental.complete(); // aturan bisnis: hanya sewa aktif yang bisa selesai
    final index = _records.indexWhere((r) => r.id == rental.id);
    if (index == -1) return;
    final updated = _records[index].copyWith(status: 'completed');
    _records[index] = updated;
    _pending[rental.id] = PendingOp.upsert(updated);
    _afterLocalChange();
  }

  void deleteRental(Rental rental) {
    _records.removeWhere((r) => r.id == rental.id);
    _pending[rental.id] = PendingOp.delete(rental.id);
    _afterLocalChange();
  }

  /// Hanya untuk pengujian di mode debug: mengantrekan sewa berdurasi 999 hari yang pasti ditolak server (batasnya 1 sampai 365), supaya tampilan "data ditolak server" bisa dicoba.
  void debugQueueInvalidRental() {
    final id = const Uuid().v4();
    final record = RentalRecord(
      id: id,
      customerName: 'Uji ditolak server',
      carId: _cars.first.id,
      durationDays: 999,
      status: 'completed',
      createdAt: DateTime.now(),
    );
    _records.add(record);
    _pending[id] = PendingOp.upsert(record);
    _afterLocalChange();
  }

  void _afterLocalChange() {
    _rebuild();
    notifyListeners();
    unawaited(_persist());
    unawaited(sync());
  }

  //  Siklus: status masuk/keluar 

  void _onAuthChanged() {
    final uid = _auth.userId;
    if (uid == _userId) return;
    if (uid == null) {
      _reset();
    } else {
      unawaited(_loadFor(uid));
    }
  }

  Future<void> _loadFor(String uid) async {
    _userId = uid;
    _loading = true;
    _lastError = null;
    notifyListeners();

    // Data lokal dibaca lebih dulu, jadi layar langsung terisi walau offline.
    final cached = await _local.loadCache(uid);
    final pending = await _local.loadPending(uid);
    if (_userId != uid) return; // sudah keluar atau ganti akun

    _records = cached;
    _pending
      ..clear()
      ..addEntries(pending.map((op) => MapEntry(op.id, op)));
    _rebuild();
    _loading = false;
    notifyListeners();
    unawaited(sync());
  }

  /// Keluar atau sesi berakhir: kosongkan tampilan. Data di penyimpanan lokal dibiarkan, termasuk antrean yang belum terkirim, jadi akun yang sama yang masuk lagi tidak kehilangan perubahannya.
  void _reset() {
    _retryTimer?.cancel();
    _userId = null;
    _records = [];
    _rentals = [];
    _pending.clear();
    _lastError = null;
    _loading = false;
    for (final car in _cars) {
      setCarAvailability(car, true);
    }
    notifyListeners();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(sync());
  }

  @override
  void dispose() {
    _retryTimer?.cancel();
    _auth.removeListener(_onAuthChanged);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  //  Sinkronisasi 

  /// Kirim antrean lalu ambil data terbaru dari server. Aman dipanggil berulang: bila sedang berjalan, dijalankan sekali lagi setelah selesai.
  Future<void> sync() async {
    final uid = _userId;
    if (uid == null) return;
    if (_syncing) {
      _syncAgain = true;
      return;
    }
    _syncing = true;
    _retryTimer?.cancel();
    notifyListeners();

    ServerRejectedException? rejected;
    try {
      final token = await _auth.validAccessToken();

      // 1. Kirim antrean satu per satu.
      for (final id in _pending.keys.toList()) {
        final op = _pending[id];
        if (op == null) continue;
        try {
          if (op.type == PendingType.upsert) {
            await _remote.upsert(op.record!, token);
          } else {
            await _remote.delete(op.id, token);
          }
          // Hanya dihapus bila tidak ada perubahan lebih baru atas id yang sama.
          if (identical(_pending[id], op)) _pending.remove(id);
        } on ServerRejectedException catch (e) {
          // Server menolak datanya: perubahan dibuang dan tampilan dikembalikan ke keadaan server pada langkah berikutnya.
          if (identical(_pending[id], op)) _pending.remove(id);
          rejected = ServerRejectedException(
            _describeRejection(e),
            e.statusCode,
            errorCode: e.errorCode,
          );
        }
      }

      // 2. Ambil data terbaru. Server dianggap benar, kecuali untuk perubahan yang masih menunggu di antrean.
      final remote = await _remote.fetchAll(token);
      if (_userId != uid) return;
      final merged = {for (final r in remote) r.id: r};
      for (final op in _pending.values) {
        if (op.type == PendingType.upsert) {
          merged[op.id] = op.record!;
        } else {
          merged.remove(op.id);
        }
      }
      _records = merged.values.toList();
      _lastError = rejected;
      _rebuild();
      await _persist();
        } on AppException catch (e) {
          _lastError = e is ServerRejectedException
            ? ServerRejectedException(
                _describeRejection(e),
                e.statusCode,
                errorCode: e.errorCode,
              )
            : e;
      } finally {
      _syncing = false;
      notifyListeners();
      if (_userId != null) _scheduleRetry();
      if (_syncAgain) {
        _syncAgain = false;
        unawaited(sync());
      }
    }
  }

  String _describeRejection(ServerRejectedException e) {
    return switch (e.errorCode) {
      '23514' => 'Data tidak memenuhi aturan di server '
          '(misalnya durasi harus 1 sampai 365 hari).',
      '23505' => 'Data tersebut sudah ada di server.',
      '42501' => 'Anda tidak berhak mengubah data ini.',
      _ => e.message,
    };
  }

  void _scheduleRetry() {
    _retryTimer?.cancel();
    final error = _lastError;
    if (error is NetworkException || error is ServerErrorException) {
      _retryTimer = Timer(retryDelay, () => unawaited(sync()));
    }
  }

  //  Penyimpanan lokal dan turunan data 

  Future<void> _persist() async {
    final uid = _userId;
    if (uid == null) return;
    try {
      await _local.saveCache(uid, _records);
      await _local.savePending(uid, _pending.values.toList());
    } catch (_) {
      // Gagal menyimpan lokal.
    }
  }

  Car? _carById(String id) {
    for (final car in _cars) {
      if (car.id == id) return car;
    }
    return null;
  }

  /// Menyusun ulang daftar Rental dan ketersediaan mobil dari data tersimpan.
  void _rebuild() {
    for (final car in _cars) {
      setCarAvailability(car, true);
    }
    final sorted = [..._records]
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    final result = <Rental>[];
    for (final r in sorted) {
      final car = _carById(r.carId);
      if (car == null) continue;
      final status = r.status == 'completed'
          ? RentalStatus.completed
          : RentalStatus.active;
      try {
        result.add(Rental.restore(
          id: r.id,
          customer: Customer(id: r.id, name: r.customerName),
          car: car,
          durationDays: r.durationDays,
          status: status,
        ));
      } on ArgumentError {
        continue; // data tidak valid dari server dilewati
      }
      if (status == RentalStatus.active) setCarAvailability(car, false);
    }
    _rentals = result;
  }
}

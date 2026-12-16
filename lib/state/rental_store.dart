import 'package:flutter/foundation.dart';

import '../models/car.dart';
import '../models/customer.dart';
import '../models/rental.dart';
import '../models/rental_status.dart';

/// Satu-satunya pemegang data aplikasi. Widget hanya membaca dan
/// memanggil fungsi di sini, tidak menyusun data sendiri.
class RentalStore extends ChangeNotifier {
  final List<Car> _cars = [
    Car(id: 'C01', brand: 'Toyota', model: 'Avanza', year: 2022, dailyRate: 350000),
    Car(id: 'C02', brand: 'Honda', model: 'Brio', year: 2021, dailyRate: 300000),
    Car(id: 'C03', brand: 'Daihatsu', model: 'Xenia', year: 2023, dailyRate: 330000),
  ];
  final List<Rental> _rentals = [];
  int _nextId = 1;

  List<Car> get cars => List.unmodifiable(_cars);
  List<Rental> get rentals => List.unmodifiable(_rentals);

  int get availableCount => _cars.where((c) => c.isAvailable).length;
  int get activeRentalCount =>
      _rentals.where((r) => r.status == RentalStatus.active).length;

  Rental? activeRentalFor(Car car) {
    for (final r in _rentals) {
      if (r.car == car && r.status == RentalStatus.active) return r;
    }
    return null;
  }

  /// Membuat sewa baru. Melempar [RentalException] atau [ArgumentError]
  /// bila data tidak valid; pemanggil yang menanganinya.
  Rental createRental({
    required String customerName,
    required Car car,
    required int durationDays,
  }) {
    final n = _nextId;
    final rental = Rental(
      id: 'R$n',
      customer: Customer(id: 'U$n', name: customerName),
      car: car,
      durationDays: durationDays,
    );
    _nextId++;
    _rentals.add(rental);
    notifyListeners();
    return rental;
  }

  void completeRental(Rental rental) {
    rental.complete();
    notifyListeners();
  }
}

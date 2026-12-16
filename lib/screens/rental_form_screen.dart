import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/car.dart';
import '../models/rental_exception.dart';
import '../state/rental_scope.dart';
import '../state/rental_store.dart';
import '../utils/format.dart';
import '../widgets/content_width.dart';

class RentalFormScreen extends StatefulWidget {
  /// Mobil yang sudah terpilih saat form dibuka dari daftar mobil (opsional).
  final Car? initialCar;

  const RentalFormScreen({super.key, this.initialCar});

  @override
  State<RentalFormScreen> createState() => _RentalFormScreenState();
}

class _RentalFormScreenState extends State<RentalFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _durationController = TextEditingController();
  Car? _selectedCar;

  @override
  void initState() {
    super.initState();
    _selectedCar = widget.initialCar;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  void _submit(BuildContext context, RentalStore store) {
    if (!_formKey.currentState!.validate()) return;

    try {
      final rental = store.createRental(
        customerName: _nameController.text.trim(),
        car: _selectedCar!,
        durationDays: int.parse(_durationController.text.trim()),
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Berhasil! ${rental.customer.name} menyewa '
            '${rental.car.brand} ${rental.car.model} selama '
            '${rental.durationDays} hari. '
            'Total ${formatRupiah(rental.totalPrice)}.',
          ),
        ),
      );
      Navigator.pop(context);
    } on RentalException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } on ArgumentError catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = RentalScope.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Form Peminjaman Mobil')),
      body: ContentWidth(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                TextFormField(
                  controller: _nameController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Nama Penyewa',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nama penyewa tidak boleh kosong!';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _durationController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'Durasi Sewa (Hari)',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final days = int.tryParse((value ?? '').trim());
                    if (days == null) return 'Durasi harus berupa angka!';
                    if (days <= 0) return 'Durasi minimal 1 hari!';
                    if (days > 365) return 'Durasi maksimal 365 hari!';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                // Semua mobil ditampilkan; yang sedang disewa dinonaktifkan.
                // Daftar item tidak berubah saat sewa dibuat, jadi nilai
                // terpilih selalu ada di dalam daftar.
                DropdownButtonFormField<Car>(
                  initialValue: _selectedCar,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Pilih Mobil',
                    border: OutlineInputBorder(),
                  ),
                  items: store.cars.map((car) {
                    final label = '${car.brand} ${car.model}'
                        '${car.isAvailable ? '' : ' (disewa)'}';
                    return DropdownMenuItem<Car>(
                      value: car,
                      enabled: car.isAvailable,
                      child: Text(label, overflow: TextOverflow.ellipsis),
                    );
                  }).toList(),
                  onChanged: (car) => setState(() => _selectedCar = car),
                  validator: (car) {
                    if (car == null) return 'Pilih mobil terlebih dahulu!';
                    if (!car.isAvailable) return 'Mobil sedang disewa!';
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => _submit(context, store),
                  child: const Text('Simpan & Sewa'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../models/car.dart';
import '../models/rental_exception.dart';
import '../state/rental_scope.dart';
import '../state/rental_store.dart';
import '../utils/format.dart';
import '../widgets/car_card.dart';
import '../widgets/content_width.dart';
import 'rental_form_screen.dart';

class CarListScreen extends StatelessWidget {
  const CarListScreen({super.key});

  Future<void> _onCarTap(
    BuildContext context,
    RentalStore store,
    Car car,
  ) async {
    // Mobil tersedia: buka form dengan mobil ini sudah terpilih.
    if (car.isAvailable) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RentalFormScreen(initialCar: car),
        ),
      );
      return;
    }

    // Mobil disewa: tawarkan menyelesaikan sewanya.
    final rental = store.activeRentalFor(car);
    if (rental == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Selesaikan sewa?'),
        content: Text(
          '${rental.customer.name} menyewa ${car.brand} ${car.model} '
          'selama ${rental.durationDays} hari '
          '(${formatRupiah(rental.totalPrice)}).',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Selesaikan'),
          ),
        ],
      ),
    );

    if (confirm != true || !context.mounted) return;

    try {
      store.completeRental(rental);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Sewa ${car.brand} ${car.model} selesai.')),
      );
    } on RentalException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = RentalScope.of(context);
    final cars = store.cars;

    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Mobil Rental')),
      body: ContentWidth(
        child: ListView.builder(
          itemCount: cars.length,
          itemBuilder: (context, index) {
            final car = cars[index];
            return CarCard(
              carName: '${car.brand} ${car.model} (${car.year})',
              carStatus: car.isAvailable
                  ? 'Tersedia, ${formatRupiah(car.dailyRate)}/hari'
                  : 'Disewa',
              onTap: () => _onCarTap(context, store, car),
            );
          },
        ),
      ),
    );
  }
}

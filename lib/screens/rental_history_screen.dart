import 'package:flutter/material.dart';

import '../models/rental.dart';
import '../models/rental_status.dart';
import '../state/rental_scope.dart';
import '../state/rental_store.dart';
import '../utils/format.dart';
import '../widgets/content_width.dart';
import '../widgets/sync_banner.dart';

class RentalHistoryScreen extends StatelessWidget {
  const RentalHistoryScreen({super.key});

  Future<void> _confirmDelete(
    BuildContext context,
    RentalStore store,
    Rental rental,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus sewa?'),
        content: Text(
          'Sewa ${rental.customer.name} '
          '(${rental.car.brand} ${rental.car.model}) akan dihapus, '
          'termasuk dari server.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok == true) store.deleteRental(rental);
  }

  @override
  Widget build(BuildContext context) {
    final store = RentalScope.of(context);
    // Terbaru di atas.
    final rentals = store.rentals.reversed.toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Sewa')),
      body: ContentWidth(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 0),
              child: SyncBanner(),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: store.sync,
                child: rentals.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: const [
                          Padding(
                            padding: EdgeInsets.all(32),
                            child: Center(child: Text('Belum ada sewa.')),
                          ),
                        ],
                      )
                    : ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: rentals.length,
                        itemBuilder: (context, index) {
                          final rental = rentals[index];
                          final active = rental.status == RentalStatus.active;
                          return ListTile(
                            leading: Icon(
                              active
                                  ? Icons.directions_car
                                  : Icons.check_circle_outline,
                            ),
                            title: Text(
                              '${rental.customer.name} - '
                              '${rental.car.brand} ${rental.car.model}',
                            ),
                            subtitle: Text(
                              '${rental.durationDays} hari, '
                              '${formatRupiah(rental.totalPrice)}, '
                              '${active ? 'Aktif' : 'Selesai'}',
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (store.isPending(rental.id))
                                  const Tooltip(
                                    message: 'Menunggu sinkronisasi',
                                    child: Icon(Icons.cloud_upload_outlined),
                                  ),
                                IconButton(
                                  tooltip: 'Hapus',
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () =>
                                      _confirmDelete(context, store, rental),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

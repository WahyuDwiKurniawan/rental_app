import 'dart:math' as math;

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';

import '../state/auth_scope.dart';
import '../state/rental_scope.dart';
import '../widgets/sync_banner.dart';
import 'car_list_screen.dart';
import 'rental_form_screen.dart';
import 'rental_history_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = RentalScope.of(context);
    final auth = AuthScope.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Aplikasi Rental Mobil'),
        actions: [
          if (kDebugMode)
            PopupMenuButton<String>(
              tooltip: 'Menu debug',
              icon: const Icon(Icons.bug_report_outlined),
              onSelected: (value) {
                if (value == 'token') auth.debugCorruptSession();
                if (value == 'tolak') store.debugQueueInvalidRental();
              },
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'token', child: Text('Rusak token')),
                PopupMenuItem(
                  value: 'tolak',
                  child: Text('Kirim data tidak valid'),
                ),
              ],
            ),
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
            onPressed: () => auth.signOut(),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          const padding = 24.0;
          // Bisa digulir (aman di landscape dan teks besar), tetap berada di
          // tengah ketika layar cukup tinggi.
          return SingleChildScrollView(
            padding: const EdgeInsets.all(padding),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: math.max(0.0, constraints.maxHeight - padding * 2),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SyncBanner(),
                      const SizedBox(height: 16),
                      Icon(
                        Icons.directions_car_filled,
                        size: 80,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Selamat Datang di Rental Mobil',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Mobil tersedia: ${store.availableCount} dari '
                        '${store.cars.length}  |  Sewa aktif: '
                        '${store.activeRentalCount}',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 32),
                      ElevatedButton.icon(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CarListScreen(),
                          ),
                        ),
                        icon: const Icon(Icons.list),
                        label: const Text('Daftar Mobil'),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                        ),
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const RentalFormScreen(),
                          ),
                        ),
                        icon: const Icon(Icons.edit_note),
                        label: const Text('Form Peminjaman'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                        ),
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const RentalHistoryScreen(),
                          ),
                        ),
                        icon: const Icon(Icons.history),
                        label: const Text('Riwayat Sewa'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../core/app_exceptions.dart';
import '../state/rental_scope.dart';

/// Menampilkan keadaan sinkronisasi. Tiap jenis kegagalan punya ikon, warna, dan kalimat sendiri, jadi pengguna bisa membedakan offline, data ditolak, dan server bermasalah.
class SyncBanner extends StatelessWidget {
  const SyncBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final store = RentalScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final error = store.lastError;
    final pending = store.pendingCount;

    IconData? icon;
    Color? background;
    Color? foreground;
    String? text;
    var canRetry = false;

    if (error != null) {
      canRetry = true;
      switch (error) {
        case NetworkException():
          icon = Icons.wifi_off;
          background = scheme.secondaryContainer;
          foreground = scheme.onSecondaryContainer;
          text = pending > 0
              ? 'Offline. $pending perubahan akan dikirim saat tersambung.'
              : 'Offline. Menampilkan data yang tersimpan.';
        case ServerRejectedException():
          icon = Icons.error_outline;
          background = scheme.errorContainer;
          foreground = scheme.onErrorContainer;
          text = 'Ditolak server: ${error.message}';
        case ServerErrorException():
          icon = Icons.cloud_off;
          background = scheme.errorContainer;
          foreground = scheme.onErrorContainer;
          text = error.message;
        case SessionExpiredException():
          icon = Icons.lock_clock;
          background = scheme.errorContainer;
          foreground = scheme.onErrorContainer;
          text = error.message;
        case NotConfiguredException():
          icon = Icons.settings;
          background = scheme.errorContainer;
          foreground = scheme.onErrorContainer;
          text = error.message;
      }
    } else if (pending > 0) {
      icon = Icons.cloud_upload_outlined;
      background = scheme.tertiaryContainer;
      foreground = scheme.onTertiaryContainer;
      text = '$pending perubahan menunggu sinkronisasi.';
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (store.isSyncing) const LinearProgressIndicator(minHeight: 3),
        if (text != null)
          Container(
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: foreground),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(text, style: TextStyle(color: foreground)),
                ),
                if (canRetry && !store.isSyncing)
                  TextButton(
                    onPressed: store.sync,
                    child: const Text('Coba lagi'),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

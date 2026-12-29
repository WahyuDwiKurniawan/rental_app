import 'package:flutter/material.dart';

import 'core/api_client.dart';
import 'data/rental_local_storage.dart';
import 'data/rental_remote_source.dart';
import 'data/session_storage.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'state/auth_scope.dart';
import 'state/auth_service.dart';
import 'state/rental_scope.dart';
import 'state/rental_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final api = ApiClient();
  final auth = AuthService(api, const SessionStorage());
  await auth.restore();
  final store = RentalStore(
    auth: auth,
    remote: RentalRemoteSource(api),
    local: RentalLocalStorage(),
  );
  runApp(RentalApp(store: store, auth: auth));
}

class RentalApp extends StatelessWidget {
  final RentalStore store;
  final AuthService auth;

  const RentalApp({super.key, required this.store, required this.auth});

  @override
  Widget build(BuildContext context) {
    // Kedua scope berada di atas MaterialApp supaya layar yang dibuka lewat Navigator.push tetap bisa mengakses store dan auth.
    return AuthScope(
      auth: auth,
      child: RentalScope(
        store: store,
        child: MaterialApp(
          title: 'Rental Mobil',
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
            useMaterial3: true,
          ),
          home: const AuthGate(),
        ),
      ),
    );
  }
}

/// Menampilkan layar masuk bila belum ada sesi, beranda bila sudah. Saat sesi berakhir, semua layar yang sedang terbuka ditutup lebih dulu.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);
    if (!auth.isSignedIn) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      });
      return const LoginScreen();
    }
    return const HomeScreen();
  }
}

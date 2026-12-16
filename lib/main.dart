import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'state/rental_scope.dart';
import 'state/rental_store.dart';

void main() {
  runApp(RentalApp(store: RentalStore()));
}

class RentalApp extends StatelessWidget {
  final RentalStore store;

  const RentalApp({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    // RentalScope berada di atas MaterialApp supaya layar yang dibuka lewat
    // Navigator.push tetap bisa mengakses store.
    return RentalScope(
      store: store,
      child: MaterialApp(
        title: 'Rental Mobil',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}

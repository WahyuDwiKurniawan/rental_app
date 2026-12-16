import 'package:flutter/widgets.dart';

import 'rental_store.dart';

/// Menyediakan [RentalStore] ke seluruh pohon widget dan membangun ulang
/// widget yang membacanya setiap kali store memanggil notifyListeners().
class RentalScope extends InheritedNotifier<RentalStore> {
  const RentalScope({
    super.key,
    required RentalStore store,
    required super.child,
  }) : super(notifier: store);

  static RentalStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<RentalScope>();
    assert(scope != null, 'RentalScope tidak ditemukan di atas widget ini.');
    return scope!.notifier!;
  }
}

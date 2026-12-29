import 'package:flutter/widgets.dart';

import 'auth_service.dart';

/// Menyediakan [AuthService] ke seluruh pohon widget.
class AuthScope extends InheritedNotifier<AuthService> {
  const AuthScope({
    super.key,
    required AuthService auth,
    required super.child,
  }) : super(notifier: auth);

  static AuthService of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AuthScope>();
    assert(scope != null, 'AuthScope tidak ditemukan di atas widget ini.');
    return scope!.notifier!;
  }
}

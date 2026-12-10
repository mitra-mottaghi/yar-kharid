import 'package:material_ui/material_ui.dart';

/// کنترل تب فعال نوار پایین، تا از هر صفحه‌ای بشه تب را عوض کرد.
class AppNav {
  AppNav._();

  static const home = 0;
  static const assistant = 1;
  static const favorites = 2;
  static const profile = 3;

  static final ValueNotifier<int> tabIndex = ValueNotifier<int>(home);

  /// سؤالی که باید به‌محض باز شدن چت برای دستیار فرستاده شود.
  static final ValueNotifier<String?> pendingQuestion =
      ValueNotifier<String?>(null);
}
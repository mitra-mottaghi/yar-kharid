import 'package:material_ui/material_ui.dart';

/// تنظیمات و اطلاعات کاربر (فعلاً فقط در حافظه‌ی اپ؛
/// بعداً از بک‌اند و حساب کاربری واقعی می‌آید).
class Settings {
  Settings._();

  static final ValueNotifier<ThemeMode> themeMode =
      ValueNotifier<ThemeMode>(ThemeMode.system);

  static final ValueNotifier<String> username =
      ValueNotifier<String>('کاربر یار خرید');

  static const email = 'user@example.com';
}
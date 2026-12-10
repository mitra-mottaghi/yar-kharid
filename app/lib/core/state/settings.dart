import 'package:material_ui/material_ui.dart';

/// تنظیمات و اطلاعات کاربر واردشده (از سرور پر می‌شود).
class Settings {
  Settings._();

  static const defaultName = 'کاربر یار خرید';

  static final ValueNotifier<ThemeMode> themeMode =
      ValueNotifier<ThemeMode>(ThemeMode.system);

  static final ValueNotifier<String> username =
      ValueNotifier<String>(defaultName);

  static final ValueNotifier<String> email = ValueNotifier<String>('');

  static final ValueNotifier<String> phone = ValueNotifier<String>('');

  /// آدرس کامل عکس پروفایل (یا null اگر عکسی نباشد).
  static final ValueNotifier<String?> avatarUrl = ValueNotifier<String?>(null);

  /// پاک کردن اطلاعات کاربر (هنگام خروج).
  static void resetProfile() {
    username.value = defaultName;
    email.value = '';
    phone.value = '';
    avatarUrl.value = null;
  }
}
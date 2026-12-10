import 'package:material_ui/material_ui.dart';
import '../../core/state/compare.dart';
import '../../core/state/favorites.dart';
import '../../core/state/session.dart';
import '../../core/state/settings.dart';
import '../../core/theme/app_colors.dart';
import '../auth/login_screen.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    await Session.logout();
    Favorites.ids.value = <String>{};
    Compare.clear();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      child: ListenableBuilder(
        listenable: Listenable.merge([
          Settings.username,
          Settings.email,
          Settings.phone,
        ]),
        builder: (context, child) {
          final name = Settings.username.value;
          final email = Settings.email.value;
          final phone = Settings.phone.value;
          final initial =
              name.isEmpty ? '؟' : String.fromCharCode(name.runes.first);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const SizedBox(height: 8),
              Column(
                children: [
                  // جای عکس پروفایل؛ انتخاب عکس در قدم بعدی اضافه می‌شود
                  CircleAvatar(
                    radius: 48,
                    backgroundColor: AppColors.green,
                    child: Text(
                      initial,
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const EditProfileScreen(),
                      ),
                    ),
                    icon: const Icon(Icons.edit_rounded, size: 18),
                    label: const Text('ویرایش پروفایل'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.email_outlined),
                      title: const Text('ایمیل'),
                      subtitle: Text(email.isEmpty ? 'ثبت نشده' : email),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.phone_iphone_rounded),
                      title: const Text('شماره موبایل'),
                      subtitle: Text(phone.isEmpty ? 'ثبت نشده' : phone),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.history_rounded),
                      title: const Text('تاریخچه‌ی گفتگوها'),
                      trailing: const Icon(Icons.chevron_left_rounded),
                      onTap: () {
                        // TODO: نمایش تاریخچه‌ی چت‌ها
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('به‌زودی')),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: const Icon(Icons.dark_mode_rounded),
                      title: const Text('حالت تیره'),
                      value: isDark,
                      onChanged: (v) {
                        Settings.themeMode.value =
                            v ? ThemeMode.dark : ThemeMode.light;
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading:
                          const Icon(Icons.logout_rounded, color: Colors.red),
                      title: const Text(
                        'خروج از حساب',
                        style: TextStyle(color: Colors.red),
                      ),
                      onTap: () => _logout(context),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
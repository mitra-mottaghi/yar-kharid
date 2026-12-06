import 'package:material_ui/material_ui.dart';
import '../../core/state/settings.dart';
import '../../core/theme/app_colors.dart';
import '../auth/login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _editName(BuildContext context) async {
    final result = await showDialog<String>(
      context: context,
      builder: (_) => _NameDialog(initial: Settings.username.value),
    );
    if (result != null && result.isNotEmpty) {
      Settings.username.value = result;
    }
  }

  void _logout(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 8),
          Column(
            children: [
              // جای عکس پروفایل؛ بعداً انتخاب عکس از گالری اضافه می‌شود
              const CircleAvatar(
                radius: 48,
                backgroundColor: AppColors.green,
                child: Icon(
                  Icons.person_rounded,
                  size: 48,
                  color: AppColors.white,
                ),
              ),
              const SizedBox(height: 12),
              ValueListenableBuilder<String>(
                valueListenable: Settings.username,
                builder: (context, name, child) {
                  return Text(
                    name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                },
              ),
              const SizedBox(height: 4),
              const Text(Settings.email),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => _editName(context),
                child: const Text('ویرایش پروفایل'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.history_rounded),
                  title: const Text('تاریخچه‌ی گفتگوها'),
                  trailing: const Icon(Icons.chevron_left_rounded),
                  onTap: () {
                    // TODO: نمایش تاریخچه‌ی چت‌ها (بعد از اتصال بک‌اند)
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
                  leading: const Icon(Icons.logout_rounded, color: Colors.red),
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
      ),
    );
  }
}

class _NameDialog extends StatefulWidget {
  final String initial;

  const _NameDialog({required this.initial});

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('ویرایش نام کاربری'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(hintText: 'نام کاربری'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('انصراف'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          child: const Text('ذخیره'),
        ),
      ],
    );
  }
}
import 'package:material_ui/material_ui.dart';
import '../state/settings.dart';
import '../theme/app_colors.dart';

/// عکس پروفایل کاربر؛ اگه عکسی نباشد، حرف اول اسم را نشان می‌دهد.
class UserAvatar extends StatelessWidget {
  final double radius;

  const UserAvatar({super.key, this.radius = 24});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([Settings.avatarUrl, Settings.username]),
      builder: (context, child) {
        final url = Settings.avatarUrl.value;
        final name = Settings.username.value;
        final initial =
            name.isEmpty ? '؟' : String.fromCharCode(name.runes.first);

        final fallback = Center(
          child: Text(
            initial,
            style: TextStyle(
              fontSize: radius * 0.8,
              fontWeight: FontWeight.bold,
              color: AppColors.white,
            ),
          ),
        );

        return Container(
          width: radius * 2,
          height: radius * 2,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.green,
          ),
          clipBehavior: Clip.antiAlias,
          child: url == null
              ? fallback
              : Image.network(
                  url,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stack) => fallback,
                ),
        );
      },
    );
  }
}
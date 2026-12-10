import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';

/// پس‌زمینه‌ی تصویری برای صفحه‌های ورود و معرفی (فقط در حالت روشن).
/// scrim میزان محو شدن تصویر زیر محتوا را تعیین می‌کند:
/// 0 یعنی تصویر کامل، 1 یعنی بدون تصویر.
class AppBackground extends StatelessWidget {
  final Widget child;
  final double scrim;

  const AppBackground({super.key, required this.child, this.scrim = 0.85});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (isDark) {
      return ColoredBox(color: AppColors.darkBg, child: child);
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/images/wallpaper.png',
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          errorBuilder: (context, error, stack) =>
              const ColoredBox(color: AppColors.cream),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.cream.withValues(alpha: 0),
                AppColors.cream.withValues(alpha: scrim),
                AppColors.cream.withValues(alpha: scrim),
              ],
              stops: const [0.0, 0.3, 1.0],
            ),
          ),
        ),
        child,
      ],
    );
  }
}
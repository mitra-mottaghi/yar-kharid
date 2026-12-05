import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkGreen,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // جای لوگو؛ بعداً با عکس خودت عوضش کن
            const Icon(
              Icons.shopping_bag_rounded,
              size: 96,
              color: AppColors.gold,
            ),
            const SizedBox(height: 16),
            const Text(
              'یار خرید',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: AppColors.gold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'هوشمندانه انتخاب کن. مطمئن خرید کن.',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.white.withValues(alpha: 0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';

/// نمایش عکس محصول از assets/images (کامل و بدون بریدگی، روی زمینه‌ی سفید).
/// اگه عکسی نباشد، یک کادر سبز با آیکن دسته‌ی محصول نشان می‌دهد.
class ProductImage extends StatelessWidget {
  final String? image;
  final String category;
  final double width;
  final double height;
  final double radius;
  final BoxFit fit;

  const ProductImage({
    super.key,
    required this.image,
    required this.category,
    required this.width,
    required this.height,
    this.radius = 12,
    this.fit = BoxFit.contain,
  });

  IconData get _icon {
    switch (category) {
      case 'موبایل':
        return Icons.smartphone_rounded;
      case 'لپ‌تاپ':
        return Icons.laptop_rounded;
      case 'لوازم خانگی':
        return Icons.kitchen_rounded;
      case 'پوشاک':
        return Icons.checkroom_rounded;
      default:
        return Icons.image_rounded;
    }
  }

  Widget _placeholder() {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [AppColors.darkGreen, AppColors.green],
        ),
      ),
      child: Center(
        child: Icon(_icon, size: height * 0.4, color: AppColors.gold),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: width,
        height: height,
        child: image == null
            ? _placeholder()
            : ColoredBox(
                color: AppColors.white,
                child: Image.asset(
                  'assets/images/$image',
                  fit: fit,
                  errorBuilder: (context, error, stack) => _placeholder(),
                ),
              ),
      ),
    );
  }
}
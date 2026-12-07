import 'package:material_ui/material_ui.dart';

class AppColors {
  static const darkGreen = Color(0xFF174C3A);
  static const green = Color(0xFF26765A);
  static const cream = Color(0xFFF5F0E5);
  static const white = Color(0xFFFFFFFF);
  static const gold = Color(0xFFC5A46D);
  static const orange = Color(0xFFE99545);
  static const darkBg = Color(0xFF0F2A21);
  static const darkField = Color(0xFF1B3D31);

  /// رنگ زمینه‌ی فیلدهای نوشتاری، متناسب با حالت روشن یا تیره
  static Color field(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? darkField
        : white;
  }
}
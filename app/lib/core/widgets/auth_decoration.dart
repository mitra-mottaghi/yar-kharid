import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';

/// ظاهر مشترک فیلدهای ورود، ثبت‌نام و ویرایش پروفایل.
InputDecoration authDecoration(BuildContext context, String hint) {
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide(color: AppColors.gold.withValues(alpha: 0.6)),
  );
  return InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: AppColors.field(context),
    border: border,
    enabledBorder: border,
  );
}
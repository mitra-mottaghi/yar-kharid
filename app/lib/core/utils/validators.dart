/// قانون‌های اعتبارسنجی فرم‌ها.
class Validators {
  Validators._();

  static final _email =
      RegExp(r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$');
  static final _phone = RegExp(r'^09[0-9]{9}$');
  static final _name = RegExp(r'^[\p{L}\u200c ]{2,30}$', unicode: true);
  static final _letter = RegExp(r'\p{L}', unicode: true);
  static final _digit = RegExp(r'[0-9]');

  /// تبدیل ارقام فارسی و عربی به انگلیسی.
  static String toEnglishDigits(String input) {
    const fa = '۰۱۲۳۴۵۶۷۸۹';
    const ar = '٠١٢٣٤٥٦٧٨٩';
    var out = input;
    for (var i = 0; i < 10; i++) {
      out = out.replaceAll(fa[i], '$i').replaceAll(ar[i], '$i');
    }
    return out;
  }

  /// ایمیل: حروف کوچک. موبایل: ارقام انگلیسی و بدون فاصله و خط تیره.
  static String normalizeIdentifier(String input) {
    final v = toEnglishDigits(input.trim());
    if (v.contains('@')) return v.toLowerCase();
    return v.replaceAll(RegExp(r'[\s\-]'), '');
  }

  static bool isEmail(String v) => _email.hasMatch(v);
  static bool isPhone(String v) => _phone.hasMatch(v);

  /// ایمیل یا شماره موبایل (اجباری).
  static String? identifier(String? input) {
    final v = normalizeIdentifier(input ?? '');
    if (v.isEmpty) return 'این فیلد را پر کنید';
    if (v.length > 60) return 'حداکثر ۶۰ کاراکتر';
    if (isEmail(v) || isPhone(v)) return null;
    return 'ایمیل یا شماره موبایل معتبر وارد کنید (مثلاً 09123456789)';
  }

  /// رمز: ۸ تا ۶۴ کاراکتر، بدون فاصله، شامل حرف و عدد.
  static String? password(String? input) {
    final v = input ?? '';
    if (v.isEmpty) return 'رمز عبور را وارد کنید';
    if (v.length < 8) return 'رمز حداقل ۸ کاراکتر باشد';
    if (v.length > 64) return 'رمز حداکثر ۶۴ کاراکتر باشد';
    if (v.contains(' ')) return 'رمز نباید فاصله داشته باشد';
    if (!_letter.hasMatch(v) || !_digit.hasMatch(v)) {
      return 'رمز باید هم حرف و هم عدد داشته باشد';
    }
    return null;
  }

  /// نام: ۲ تا ۳۰ کاراکتر، فقط حروف و فاصله.
  static String? name(String? input) {
    final v = (input ?? '').trim();
    if (v.isEmpty) return 'نام را وارد کنید';
    if (!_name.hasMatch(v)) return 'نام باید ۲ تا ۳۰ حرف باشد (بدون عدد و نماد)';
    return null;
  }

  /// ایمیل اختیاری (برای ویرایش پروفایل).
  static String? optionalEmail(String? input) {
    final v = normalizeIdentifier(input ?? '');
    if (v.isEmpty) return null;
    return isEmail(v) && v.length <= 60 ? null : 'ایمیل معتبر نیست';
  }

  /// موبایل اختیاری (برای ویرایش پروفایل).
  static String? optionalPhone(String? input) {
    final v = normalizeIdentifier(input ?? '');
    if (v.isEmpty) return null;
    return isPhone(v) ? null : 'شماره موبایل معتبر نیست (مثلاً 09123456789)';
  }
}
import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import '../shell/main_shell.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _idController = TextEditingController();
  final _passController = TextEditingController();
  bool _hidePass = true;

  @override
  void dispose() {
    _idController.dispose();
    _passController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    // TODO: اتصال به بک‌اند (در قدم‌های بعدی)؛ فعلاً مستقیم وارد اپ می‌شویم
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const MainShell()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  // جای لوگو؛ بعداً با عکس خودت عوضش کن
                  const Icon(
                    Icons.shopping_bag_rounded,
                    size: 64,
                    color: AppColors.green,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'یار خرید',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),
                  const Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      'خوش آمدید!',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text('لطفاً وارد حساب خود شوید'),
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _idController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: _decoration('شماره موبایل یا ایمیل'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'این فیلد را پر کنید'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _passController,
                    obscureText: _hidePass,
                    decoration: _decoration('رمز عبور').copyWith(
                      suffixIcon: IconButton(
                        icon: Icon(
                          _hidePass ? Icons.visibility_off : Icons.visibility,
                        ),
                        onPressed: () => setState(() => _hidePass = !_hidePass),
                      ),
                    ),
                    validator: (v) => (v == null || v.length < 6)
                        ? 'رمز حداقل ۶ کاراکتر باشد'
                        : null,
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton(
                      onPressed: () {},
                      child: const Text('فراموشی رمز؟'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: _submit,
                    child: const Text('ورود به حساب'),
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () {},
                    child: const Text('ثبت‌نام در یار خرید'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _decoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: AppColors.field(context),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AppColors.gold.withValues(alpha: 0.6)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AppColors.gold.withValues(alpha: 0.6)),
      ),
    );
  }
}
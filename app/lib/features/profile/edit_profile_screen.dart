import 'package:material_ui/material_ui.dart';
import '../../core/state/settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/auth_decoration.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController =
      TextEditingController(text: Settings.username.value);
  late final _emailController =
      TextEditingController(text: Settings.email.value);
  late final _phoneController =
      TextEditingController(text: Settings.phone.value);

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final email = Validators.normalizeIdentifier(_emailController.text);
    final phone = Validators.normalizeIdentifier(_phoneController.text);

    if (email.isEmpty && phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('حداقل یکی از ایمیل یا شماره موبایل لازم است'),
        ),
      );
      return;
    }

    Settings.username.value = _nameController.text.trim();
    Settings.email.value = email;
    Settings.phone.value = phone;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تغییرات ذخیره شد')),
    );
    Navigator.of(context).pop();
  }

  InputDecoration _field(String label) {
    return authDecoration(context, '').copyWith(labelText: label);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ویرایش پروفایل')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // جای عکس پروفایل؛ انتخاب عکس بعداً اضافه می‌شود
          const Center(
            child: CircleAvatar(
              radius: 44,
              backgroundColor: AppColors.green,
              child: Icon(
                Icons.person_rounded,
                size: 44,
                color: AppColors.white,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: _field('نام'),
                  validator: Validators.name,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: _field('ایمیل'),
                  validator: Validators.optionalEmail,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: _field('شماره موبایل'),
                  validator: Validators.optionalPhone,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _save,
                  child: const Text('ذخیره تغییرات'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/services/api_client.dart';
import '../../core/state/session.dart';
import '../../core/state/settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/auth_decoration.dart';
import '../../core/widgets/user_avatar.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  static const _maxAvatarBytes = 2 * 1024 * 1024;

  final _formKey = GlobalKey<FormState>();
  late final _nameController =
      TextEditingController(text: Settings.username.value);
  late final _emailController =
      TextEditingController(text: Settings.email.value);
  late final _phoneController =
      TextEditingController(text: Settings.phone.value);

  bool _saving = false;
  bool _uploading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _pickAvatar() async {
    if (_uploading) return;

    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      imageQuality: 85,
    );
    if (file == null) return;

    final bytes = await file.readAsBytes();
    if (!mounted) return;

    if (bytes.length > _maxAvatarBytes) {
      _showMessage('حجم عکس حداکثر ۲ مگابایت باشد');
      return;
    }

    setState(() => _uploading = true);
    try {
      await Session.uploadAvatar(
        bytes,
        file.name.isEmpty ? 'avatar' : file.name,
      );
      if (!mounted) return;
      _showMessage('عکس پروفایل ذخیره شد');
    } on ApiException catch (e) {
      if (!mounted) return;
      _showMessage(e.message);
    } catch (_) {
      if (!mounted) return;
      _showMessage('مشکلی پیش آمد، دوباره تلاش کن');
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final email = Validators.normalizeIdentifier(_emailController.text);
    final phone = Validators.normalizeIdentifier(_phoneController.text);

    if (email.isEmpty && phone.isEmpty) {
      _showMessage('حداقل یکی از ایمیل یا شماره موبایل لازم است');
      return;
    }

    setState(() => _saving = true);
    try {
      await Session.updateProfile(
        name: _nameController.text.trim(),
        email: email,
        phone: phone,
      );
      if (!mounted) return;
      _showMessage('تغییرات ذخیره شد');
      Navigator.of(context).pop();
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      _showMessage(e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      _showMessage('مشکلی پیش آمد، دوباره تلاش کن');
    }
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
          Center(
            child: Stack(
              children: [
                InkWell(
                  customBorder: const CircleBorder(),
                  onTap: _pickAvatar,
                  child: const UserAvatar(radius: 48),
                ),
                if (_uploading)
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.black38,
                      ),
                      child: const Center(
                        child: SizedBox(
                          width: 28,
                          height: 28,
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                PositionedDirectional(
                  bottom: 0,
                  end: 0,
                  child: Material(
                    color: AppColors.orange,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: _pickAvatar,
                      child: const Padding(
                        padding: EdgeInsets.all(8),
                        child: Icon(
                          Icons.camera_alt_rounded,
                          size: 18,
                          color: AppColors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Center(
            child: TextButton(
              onPressed: _pickAvatar,
              child: const Text('تغییر عکس پروفایل'),
            ),
          ),
          const SizedBox(height: 16),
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
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.white,
                          ),
                        )
                      : const Text('ذخیره تغییرات'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
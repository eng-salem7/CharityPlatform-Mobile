import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../models/user_model.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import '../shared/main_layout_view.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  UserRole _selectedRole = UserRole.donor;
  bool _obscurePassword = true;

  String? _idFrontPath;
  String? _idBackPath;
  String? _selfiePath;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source, Function(String) onPicked) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        onPicked(pickedFile.path);
      });
    }
  }

  void _onRegister() async {
    if (_formKey.currentState!.validate()) {
      if (_idFrontPath == null || _idBackPath == null || _selfiePath == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('الرجاء إرفاق جميع صور الهوية المطلوبة'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      final authController = context.read<AuthController>();
      final success = await authController.register(
        fullName: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
        phone: _phoneController.text.trim(),
        address: _addressController.text.trim(),
        role: _selectedRole,
        idFrontImagePath: _idFrontPath!,
        idBackImagePath: _idBackPath!,
        selfieImagePath: _selfiePath!,
      );

      if (success && mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const MainLayoutView()),
          (route) => false,
        );
      } else if (mounted && authController.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(authController.errorMessage!),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authController = context.watch<AuthController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('إنشاء حساب جديد'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Role Selection Tabs
                const Text(
                  'نوع الحساب:',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _buildRoleOption('متبرع', Icons.volunteer_activism, UserRole.donor),
                    const SizedBox(width: 8),
                    _buildRoleOption('مستفيد', Icons.person_pin_circle, UserRole.beneficiary),
                    const SizedBox(width: 8),
                    _buildRoleOption('جمعية', Icons.corporate_fare, UserRole.charity),
                  ],
                ),
                const SizedBox(height: 20),

                // Full Name
                CustomTextField(
                  controller: _nameController,
                  label: _selectedRole == UserRole.charity ? 'اسم الجمعية الخيرية' : 'الاسم الكامل',
                  hint: _selectedRole == UserRole.charity ? 'جمعية البر والإحسان' : 'عبدالله أحمد',
                  prefixIcon: Icons.person_outline,
                  validator: (val) {
                    if (val == null || val.isEmpty) return 'يرجى إدخال الاسم';
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // Email
                CustomTextField(
                  controller: _emailController,
                  label: 'البريد الإلكتروني',
                  hint: 'example@email.com',
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: (val) {
                    if (val == null || val.isEmpty) return 'يرجى إدخال البريد الإلكتروني';
                    if (!val.contains('@')) return 'البريد الإلكتروني غير صحيح';
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // Password
                CustomTextField(
                  controller: _passwordController,
                  label: 'كلمة المرور',
                  hint: '••••••••',
                  prefixIcon: Icons.lock_outline,
                  obscureText: _obscurePassword,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility_off : Icons.visibility,
                      color: AppColors.textSecondaryLight,
                      size: 20,
                    ),
                    onPressed: () {
                      setState(() => _obscurePassword = !_obscurePassword);
                    },
                  ),
                  validator: (val) {
                    if (val == null || val.isEmpty) return 'يرجى إدخال كلمة المرور';
                    if (val.length < 6) return 'كلمة المرور يجب ألا تقل عن 6 أحرف';
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // Phone
                CustomTextField(
                  controller: _phoneController,
                  label: 'رقم الهاتف (اختياري)',
                  hint: '05xxxxxxxx',
                  prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 14),

                // Address
                CustomTextField(
                  controller: _addressController,
                  label: 'العنوان أو المدينة (اختياري)',
                  hint: 'الرياض - حي النرجس',
                  prefixIcon: Icons.location_on_outlined,
                ),
                const SizedBox(height: 14),

                // ID Verification Documents
                const Text(
                  'الوثائق المطلوبة (يجب إرفاق جميع الصور):',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                _buildImagePickerRow(
                  label: 'صورة الهوية (أمام)',
                  imagePath: _idFrontPath,
                  onPick: (path) => setState(() => _idFrontPath = path),
                ),
                const SizedBox(height: 8),
                _buildImagePickerRow(
                  label: 'صورة الهوية (خلف)',
                  imagePath: _idBackPath,
                  onPick: (path) => setState(() => _idBackPath = path),
                ),
                const SizedBox(height: 8),
                _buildImagePickerRow(
                  label: 'سيلفي مع الهوية',
                  imagePath: _selfiePath,
                  onPick: (path) => setState(() => _selfiePath = path),
                ),
                const SizedBox(height: 28),

                // Submit Button
                CustomButton(
                  text: 'إنشاء الحساب',
                  onPressed: _onRegister,
                  isLoading: authController.isLoading,
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImagePickerRow({
    required String label,
    required String? imagePath,
    required Function(String) onPick,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textPrimaryLight)),
        Row(
          children: [
            if (imagePath != null)
              const Icon(Icons.check_circle, color: Colors.green, size: 20),
            if (imagePath != null) const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: () => _showImageSourceDialog(onPick),
              icon: const Icon(Icons.upload_file, size: 16),
              label: Text(imagePath == null ? 'إرفاق' : 'تغيير', style: const TextStyle(fontSize: 12)),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
            ),
          ],
        )
      ],
    );
  }

  void _showImageSourceDialog(Function(String) onPick) {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('الكاميرا'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera, onPick);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('المعرض'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery, onPick);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleOption(String label, IconData icon, UserRole role) {
    final isSelected = _selectedRole == role;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedRole = role),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary
                : Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.borderLight,
              width: 1.5,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppColors.primary.withAlpha(50),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    )
                  ]
                : [],
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: isSelected ? Colors.white : AppColors.textSecondaryLight,
                size: 24,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textPrimaryLight,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

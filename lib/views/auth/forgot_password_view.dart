import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../core/constants/app_colors.dart';
import '../widgets/app_logo.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';

/// Password recovery via Firebase Auth.
///
/// Firebase resets passwords through a link sent by email — there is no
/// verification code and no in-app password form. So this screen has a
/// single step: the user enters their registered email, we send the reset
/// link, and the user completes the reset by tapping the link in the
/// email. The old two-step flow (verify email, then type a new password
/// in the app) did not match Firebase behaviour and has been removed.
class ForgotPasswordView extends StatefulWidget {
  final String? initialEmail;

  const ForgotPasswordView({
    super.key,
    this.initialEmail,
  });

  @override
  State<ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<ForgotPasswordView> {
  final _emailFormKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _linkSent = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialEmail != null && widget.initialEmail!.isNotEmpty) {
      _emailController.text = widget.initialEmail!;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _onSendResetLink() async {
    if (!_emailFormKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final authController = context.read<AuthController>();
    final success =
        await authController.forgotPassword(_emailController.text.trim());

    if (success && mounted) {
      setState(() => _linkSent = true);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            authController.errorMessage ?? 'لم يتم العثور على الحساب',
          ),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authController = context.watch<AuthController>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final secondaryColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    return Scaffold(
      appBar: AppBar(
        title: const Text('استعادة كلمة المرور'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 12),
              const Center(child: AppLogo(size: 84)),
              const SizedBox(height: 16),
              Text(
                _linkSent ? 'تحقق من بريدك الإلكتروني' : 'نسيت كلمة المرور؟',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _linkSent
                    ? 'أرسلنا رابط إعادة تعيين كلمة المرور إلى ${_emailController.text}.\nافتح بريدك واضغط على الرابط، ثم اختر كلمة مرور جديدة من الصفحة التي ستفتح لك.'
                    : 'أدخل بريدك الإلكتروني المسجل في المنصة، وسنرسل لك رابطاً لإعادة تعيين كلمة المرور.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: secondaryColor,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 28),
              if (!_linkSent)
                Form(
                  key: _emailFormKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CustomTextField(
                        controller: _emailController,
                        label: 'البريد الإلكتروني',
                        hint: 'example@gmail.com',
                        keyboardType: TextInputType.emailAddress,
                        prefixIcon: Icons.email_outlined,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'يرجى إدخال البريد الإلكتروني';
                          }
                          if (!value.contains('@') || !value.contains('.')) {
                            return 'يرجى إدخال بريد إلكتروني صالح';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),
                      CustomButton(
                        text: 'إرسال رابط إعادة التعيين',
                        icon: Icons.email_outlined,
                        isLoading: authController.isLoading,
                        onPressed: _onSendResetLink,
                      ),
                    ],
                  ),
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(
                      child: Icon(
                        Icons.mark_email_read_outlined,
                        color: AppColors.success,
                        size: 64,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withAlpha(15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.primary.withAlpha(60),
                        ),
                      ),
                      child: const Text(
                        'لم يصلك الرابط؟ تحقق من مجلد البريد غير المرغوب (Spam)، أو تأكد من صحة البريد ثم أعد الإرسال.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, height: 1.6),
                      ),
                    ),
                    const SizedBox(height: 24),
                    CustomButton(
                      text: 'إعادة إرسال الرابط',
                      icon: Icons.refresh,
                      isOutlined: true,
                      isLoading: authController.isLoading,
                      onPressed: () {
                        setState(() => _linkSent = false);
                        _onSendResetLink();
                      },
                    ),
                    const SizedBox(height: 12),
                    CustomButton(
                      text: 'العودة لتسجيل الدخول',
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'تذكرت كلمة المرور؟',
                    style: TextStyle(color: secondaryColor),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      'تسجيل الدخول',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

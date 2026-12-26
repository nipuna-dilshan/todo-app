import 'package:material_ui/material_ui.dart';
import 'package:task_app/screens/home_screen.dart';
import 'package:task_app/services/auth_service.dart';
import 'package:task_app/theme/app_theme.dart';
import 'package:task_app/utils/form_validators.dart';
import 'package:task_app/widgets/app_text_field.dart';
import 'package:task_app/widgets/auth_header.dart';
import 'package:task_app/widgets/primary_button.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({
    super.key,
    required this.authService,
    required this.loginScreenBuilder,
  });

  final AuthService authService;
  final WidgetBuilder loginScreenBuilder;

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _signUp() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) {
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);

    try {
      await widget.authService.signUp(
        name: _nameController.text,
        email: _emailController.text,
        password: _passwordController.text,
      );
      if (!mounted) {
        return;
      }
      Navigator.of(context).pushAndRemoveUntil<void>(
        MaterialPageRoute<void>(
          builder: (_) => HomeScreen(
            authService: widget.authService,
            loginScreenBuilder: widget.loginScreenBuilder,
          ),
        ),
        (_) => false,
      );
    } on AuthServiceException catch (error) {
      if (!mounted) {
        return;
      }
      _showError(error.message);
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.danger),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pageMargin,
                vertical: AppSpacing.section,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const AuthHeader(
                      title: 'Create Account',
                      subtitle: 'Start organizing your personal tasks today',
                    ),
                    const SizedBox(height: AppSpacing.extraLarge),
                    AppTextField(
                      label: 'Full name',
                      hintText: 'Your name',
                      controller: _nameController,
                      textInputAction: TextInputAction.next,
                      unfocusOnTapOutside: true,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Name is required.';
                        }
                        return null;
                      },
                      prefixIcon: const Icon(
                        Icons.person_outline,
                        color: AppColors.inkSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.medium),
                    AppTextField(
                      label: 'Email address',
                      hintText: 'name@example.com',
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      validator: validateEmail,
                      unfocusOnTapOutside: true,
                      prefixIcon: const Icon(
                        Icons.mail_outline,
                        color: AppColors.inkSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.medium),
                    AppTextField(
                      label: 'Password',
                      hintText: 'At least 6 characters',
                      controller: _passwordController,
                      textInputAction: TextInputAction.next,
                      validator: validatePassword,
                      obscureText: _obscurePassword,
                      unfocusOnTapOutside: true,
                      prefixIcon: const Icon(
                        Icons.lock_outline,
                        color: AppColors.inkSecondary,
                      ),
                      suffixIcon: IconButton(
                        tooltip: _obscurePassword
                            ? 'Show password'
                            : 'Hide password',
                        onPressed: () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.medium),
                    AppTextField(
                      label: 'Confirm password',
                      hintText: 'Re-enter your password',
                      controller: _confirmPasswordController,
                      textInputAction: TextInputAction.done,
                      validator: (value) {
                        final passwordError = validatePassword(
                          _passwordController.text,
                        );
                        if (passwordError != null) {
                          return passwordError;
                        }
                        if (value != _passwordController.text) {
                          return 'Passwords do not match.';
                        }
                        return null;
                      },
                      obscureText: _obscureConfirmPassword,
                      unfocusOnTapOutside: true,
                      prefixIcon: const Icon(
                        Icons.lock_outline,
                        color: AppColors.inkSecondary,
                      ),
                      suffixIcon: IconButton(
                        tooltip: _obscureConfirmPassword
                            ? 'Show password'
                            : 'Hide password',
                        onPressed: () => setState(
                          () => _obscureConfirmPassword =
                              !_obscureConfirmPassword,
                        ),
                        icon: Icon(
                          _obscureConfirmPassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.large),
                    PrimaryButton(
                      label: _isSubmitting
                          ? 'Creating account...'
                          : 'Create account',
                      icon: Icons.arrow_forward,
                      onPressed: _isSubmitting ? null : _signUp,
                      isLoading: _isSubmitting,
                    ),
                    const SizedBox(height: AppSpacing.small),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Text('Already have an account?'),
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Sign in'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

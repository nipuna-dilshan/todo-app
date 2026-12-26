import 'package:material_ui/material_ui.dart';
import 'package:task_app/screens/home_screen.dart';
import 'package:task_app/screens/sign_up_screen.dart';
import 'package:task_app/screens/forgot_password_screen.dart';
import 'package:task_app/services/auth_service.dart';
import 'package:task_app/theme/app_theme.dart';
import 'package:task_app/utils/form_validators.dart';
import 'package:task_app/widgets/app_text_field.dart';
import 'package:task_app/widgets/auth_header.dart';
import 'package:task_app/widgets/primary_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.authService});

  final AuthService authService;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) {
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);

    try {
      await widget.authService.signIn(
        email: _emailController.text,
        password: _passwordController.text,
      );
      if (!mounted) {
        return;
      }
      _openHome();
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

  void _openHome() {
    Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(
        builder: (_) => HomeScreen(
          authService: widget.authService,
          loginScreenBuilder: (_) =>
              LoginScreen(authService: widget.authService),
        ),
      ),
      (_) => false,
    );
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
                      title: 'Welcome back',
                      subtitle: 'Sign in to access your personal tasks',
                    ),
                    const SizedBox(height: AppSpacing.section),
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
                    const SizedBox(height: AppSpacing.large),
                    AppTextField(
                      label: 'Password',
                      hintText: 'Enter your password',
                      controller: _passwordController,
                      textInputAction: TextInputAction.done,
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
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => ForgotPasswordScreen(
                                authService: widget.authService,
                              ),
                            ),
                          );
                        },
                        child: const Text('Forgot your password?'),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.small),
                    PrimaryButton(
                      label: _isSubmitting ? 'Signing in...' : 'Sign in',
                      icon: Icons.arrow_forward,
                      onPressed: _isSubmitting ? null : _signIn,
                      isLoading: _isSubmitting,
                    ),
                    const SizedBox(height: AppSpacing.medium),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Text('New here?'),
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => SignUpScreen(
                                  authService: widget.authService,
                                  loginScreenBuilder: (_) => LoginScreen(
                                    authService: widget.authService,
                                  ),
                                ),
                              ),
                            );
                          },
                          child: const Text('Create an account'),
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

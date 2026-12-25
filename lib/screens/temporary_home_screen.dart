import 'package:material_ui/material_ui.dart';
import 'package:task_app/screens/login_screen.dart';
import 'package:task_app/services/auth_service.dart';
import 'package:task_app/theme/app_theme.dart';
import 'package:task_app/widgets/confirm_dialog.dart';
import 'package:task_app/widgets/primary_button.dart';

class TemporaryHomeScreen extends StatefulWidget {
  const TemporaryHomeScreen({super.key, required this.authService});

  final AuthService authService;

  @override
  State<TemporaryHomeScreen> createState() => _TemporaryHomeScreenState();
}

class _TemporaryHomeScreenState extends State<TemporaryHomeScreen> {
  bool _isSigningOut = false;

  Future<void> _confirmSignOut() async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Log out?',
      message: 'Are you sure you want to log out?',
      confirmLabel: 'Log out',
      isDestructive: true,
    );
    if (!mounted || !confirmed) {
      return;
    }

    setState(() => _isSigningOut = true);
    try {
      await widget.authService.signOut();
      if (!mounted) {
        return;
      }
      Navigator.of(context).pushAndRemoveUntil<void>(
        MaterialPageRoute<void>(
          builder: (_) => LoginScreen(authService: widget.authService),
        ),
        (_) => false,
      );
    } on AuthServiceException catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.message),
          backgroundColor: AppColors.danger,
        ),
      );
      setState(() => _isSigningOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.authService.displayName;
    final email = widget.authService.email;

    return Scaffold(
      appBar: AppBar(title: const Text('My Tasks')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.pageMargin),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.task_alt,
                    size: 56,
                    color: AppColors.primary,
                  ),
                  const SizedBox(height: AppSpacing.medium),
                  Text(
                    name == null || name.isEmpty
                        ? 'You’re signed in'
                        : 'Welcome, $name',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  if (email != null) ...[
                    const SizedBox(height: AppSpacing.small),
                    Text(
                      email,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: AppColors.inkSecondary),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.section),
                  PrimaryButton(
                    label: _isSigningOut ? 'Logging out...' : 'Log out',
                    icon: Icons.logout,
                    onPressed: _isSigningOut ? null : _confirmSignOut,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

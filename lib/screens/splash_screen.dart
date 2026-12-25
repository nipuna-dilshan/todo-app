import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:task_app/screens/home_screen.dart';
import 'package:task_app/screens/login_screen.dart';
import 'package:task_app/services/auth_service.dart';
import 'package:task_app/theme/app_theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, this.authService});

  final AuthService? authService;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late final AuthService _authService;

  @override
  void initState() {
    super.initState();
    _authService = widget.authService ?? AuthService();
    unawaited(_routeAfterSplash());
  }

  Future<void> _routeAfterSplash() async {
    final authState = _authService.authStateChanges().first;
    final minimumDuration = Future<void>.delayed(const Duration(seconds: 2));
    final isSignedIn = await authState;
    if (!mounted) {
      return;
    }
    await minimumDuration;
    if (!mounted) {
      return;
    }

    final Widget destination = isSignedIn
        ? HomeScreen(
            authService: _authService,
            loginScreenBuilder: (_) =>
                LoginScreen(authService: _authService),
          )
        : LoginScreen(authService: _authService);
    Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(builder: (_) => destination),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.ink, width: 2),
                  boxShadow: const [
                    BoxShadow(color: AppColors.ink, offset: Offset(0, 3)),
                  ],
                ),
                child: const Icon(
                  Icons.check,
                  color: AppColors.onPrimary,
                  size: 38,
                ),
              ),
              const SizedBox(height: AppSpacing.large),
              Text(
                'My Tasks',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: AppSpacing.section),
              const CircularProgressIndicator(),
            ],
          ),
        ),
      ),
    );
  }
}

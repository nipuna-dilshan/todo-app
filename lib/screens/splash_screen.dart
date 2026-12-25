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

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AuthService _authService;
  late final AnimationController _dotsController;

  @override
  void initState() {
    super.initState();
    _authService = widget.authService ?? AuthService();
    _dotsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
    unawaited(_routeAfterSplash());
  }

  @override
  void dispose() {
    _dotsController.dispose();
    super.dispose();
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
            loginScreenBuilder: (_) => LoginScreen(authService: _authService),
          )
        : LoginScreen(authService: _authService);
    Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(builder: (_) => destination),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.pageMargin),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      border: Border.all(color: AppColors.ink, width: 2),
                      borderRadius: BorderRadius.circular(AppRadii.card),
                      boxShadow: const [
                        BoxShadow(color: AppColors.ink, offset: Offset(0, 4)),
                      ],
                    ),
                    child: AspectRatio(
                      aspectRatio: 1.79,
                      child: Image.asset(
                        'assets/images/splash_illustration.jpg',
                        key: const ValueKey('splash-illustration'),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.section),
                  Text(
                    'My Tasks',
                    style: theme.textTheme.displayMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.small),
                  Text(
                    'One thing at a time.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 16,
                      color: AppColors.inkSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.medium),
                  Text(
                    'Powered by Firebase Cloud Firestore',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.inkSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.section),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _SplashDot(
                        color: AppColors.primary,
                        index: 0,
                        animation: _dotsController,
                      ),
                      const SizedBox(width: AppSpacing.small),
                      _SplashDot(
                        color: AppColors.secondary,
                        index: 1,
                        animation: _dotsController,
                      ),
                      const SizedBox(width: AppSpacing.small),
                      _SplashDot(
                        color: AppColors.tertiary,
                        index: 2,
                        animation: _dotsController,
                      ),
                    ],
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

class _SplashDot extends StatelessWidget {
  const _SplashDot({
    required this.color,
    required this.index,
    required this.animation,
  });

  final Color color;
  final int index;
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      child: Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      builder: (context, child) {
        final phase = (animation.value * 3 - index) % 3;
        final pulse = (1 - (phase - 0.5).abs() * 2).clamp(0.0, 1.0);
        return Opacity(
          opacity: 0.45 + pulse * 0.55,
          child: Transform.scale(
            key: ValueKey('splash-loading-dot-$index'),
            scale: 0.9 + pulse * 0.25,
            child: child,
          ),
        );
      },
    );
  }
}

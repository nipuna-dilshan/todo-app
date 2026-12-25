import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_app/main.dart';
import 'package:task_app/screens/splash_screen.dart';
import 'package:task_app/services/auth_service.dart';
import 'package:task_app/theme/app_theme.dart';

class _SignedOutAuthService extends AuthService {
  @override
  Stream<bool> authStateChanges() => Stream<bool>.value(false);
}

void main() {
  testWidgets('My Tasks routes to login after the splash screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(MyApp(authService: _SignedOutAuthService()));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.byType(SplashScreen), findsNothing);
    expect(find.text('Welcome back'), findsOneWidget);

    final context = tester.element(find.byType(Scaffold));
    expect(Theme.of(context).useMaterial3, isTrue);
    expect(Theme.of(context).colorScheme.primary, AppColors.primary);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_app/models/task.dart';
import 'package:task_app/main.dart';
import 'package:task_app/screens/home_screen.dart';
import 'package:task_app/screens/splash_screen.dart';
import 'package:task_app/services/auth_service.dart';
import 'package:task_app/services/task_service.dart';
import 'package:task_app/theme/app_theme.dart';

class _TestAuthService extends AuthService {
  @override
  Stream<bool> authStateChanges() => Stream<bool>.value(false);

  @override
  String? get displayName => 'Test User';

  @override
  String? get email => 'test@example.com';
}

class _FakeTaskService extends TaskService {
  _FakeTaskService(this.tasks);

  final List<Task> tasks;

  @override
  Stream<List<Task>> watchTasks() => Stream<List<Task>>.value(tasks);
}

void main() {
  testWidgets('My Tasks routes to login after the splash screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(MyApp(authService: _TestAuthService()));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.byType(SplashScreen), findsNothing);
    expect(find.text('Welcome back'), findsOneWidget);

    final context = tester.element(find.byType(Scaffold));
    expect(Theme.of(context).useMaterial3, isTrue);
    expect(Theme.of(context).colorScheme.primary, AppColors.primary);
  });

  testWidgets('Tasks and Completed show their filtered task lists', (
    WidgetTester tester,
  ) async {
    final taskService = _FakeTaskService([
      const Task(
        id: 'active',
        title: 'Active task',
        description: 'Needs finishing',
        isCompleted: false,
        createdAt: null,
      ),
      const Task(
        id: 'completed',
        title: 'Completed task',
        description: '',
        isCompleted: true,
        createdAt: null,
      ),
    ]);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: HomeScreen(
          authService: _TestAuthService(),
          taskService: taskService,
          loginScreenBuilder: (_) => const SizedBox.shrink(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Active task'), findsOneWidget);
    expect(find.text('Completed task'), findsNothing);

    await tester.tap(find.text('Completed'));
    await tester.pumpAndSettle();

    expect(find.text('Completed task'), findsOneWidget);
    expect(find.text('Active task'), findsNothing);
  });
}

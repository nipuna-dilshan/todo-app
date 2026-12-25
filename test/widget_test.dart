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

class _RecordingAuthService extends _TestAuthService {
  bool didSignOut = false;

  @override
  Future<void> signOut() async {
    didSignOut = true;
  }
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
    expect(find.byKey(const ValueKey('splash-illustration')), findsOneWidget);
    expect(find.text('One thing at a time.'), findsOneWidget);
    expect(find.text('Powered by Firebase Cloud Firestore'), findsOneWidget);
    double dotScale(String key) => tester
        .widget<Transform>(find.byKey(ValueKey(key)))
        .transform
        .entry(0, 0);

    final dotScales = <double>[];
    for (var frame = 0; frame < 12; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
      dotScales.add(dotScale('splash-loading-dot-0'));
    }
    expect(dotScales.any((scale) => scale < 1), isTrue);
    expect(
      dotScales.any((scale) => scale > 1.05),
      isTrue,
      reason: 'Dot scales during animation: $dotScales',
    );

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

  testWidgets('Profile shows task counts and confirms logout', (
    WidgetTester tester,
  ) async {
    final authService = _RecordingAuthService();
    final taskService = _FakeTaskService([
      const Task(
        id: 'active-1',
        title: 'Active task 1',
        description: '',
        isCompleted: false,
        createdAt: null,
      ),
      const Task(
        id: 'active-2',
        title: 'Active task 2',
        description: '',
        isCompleted: false,
        createdAt: null,
      ),
      const Task(
        id: 'completed-1',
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
          authService: authService,
          taskService: taskService,
          loginScreenBuilder: (_) => const SizedBox.shrink(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();

    expect(find.text('Test User'), findsOneWidget);
    expect(find.text('test@example.com'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('profile-total-count')),
        matching: find.text('3'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('profile-active-count')),
        matching: find.text('2'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('profile-completed-count')),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );

    await tester.ensureVisible(find.text('Log out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    expect(find.text('Log out?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(authService.didSignOut, isFalse);

    await tester.ensureVisible(find.text('Log out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log out').last);
    await tester.pumpAndSettle();
    expect(authService.didSignOut, isTrue);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_app/models/task.dart';
import 'package:task_app/main.dart';
import 'package:task_app/screens/login_screen.dart';
import 'package:task_app/screens/home_screen.dart';
import 'package:task_app/screens/forgot_password_screen.dart';
import 'package:task_app/screens/sign_up_screen.dart';
import 'package:task_app/screens/splash_screen.dart';
import 'package:task_app/screens/task_form_screen.dart';
import 'package:task_app/services/auth_service.dart';
import 'package:task_app/services/task_service.dart';
import 'package:task_app/theme/app_theme.dart';
import 'package:task_app/widgets/notification_bell_icon.dart';
import 'package:task_app/widgets/primary_button.dart';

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
  testWidgets('Primary button stays purple and shows a white loading spinner', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: PrimaryButton(
            label: 'Signing in...',
            onPressed: null,
            isLoading: true,
          ),
        ),
      ),
    );

    final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
    expect(button.onPressed, isNull);
    expect(
      button.style!.backgroundColor!.resolve({WidgetState.disabled}),
      AppColors.primary,
    );
    expect(
      button.style!.foregroundColor!.resolve({WidgetState.disabled}),
      AppColors.onPrimary,
    );
    expect(
      button.style!.overlayColor!.resolve({WidgetState.pressed}),
      Colors.transparent,
    );
    final spinner = tester.widget<CircularProgressIndicator>(
      find.byType(CircularProgressIndicator),
    );
    expect(spinner.color, AppColors.onPrimary);
  });

  testWidgets('Forgot password screen does not show a back arrow', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: ForgotPasswordScreen(authService: _TestAuthService()),
      ),
    );

    expect(find.text('Reset Your Password'), findsOneWidget);
    expect(find.byTooltip('Back to login'), findsNothing);
  });

  testWidgets('Auth screens unfocus fields when tapping outside', (
    WidgetTester tester,
  ) async {
    final screens = <(Widget, String)>[
      (LoginScreen(authService: _TestAuthService()), 'Welcome back'),
      (
        SignUpScreen(
          authService: _TestAuthService(),
          loginScreenBuilder: (_) => const SizedBox.shrink(),
        ),
        'Create Account',
      ),
      (
        ForgotPasswordScreen(authService: _TestAuthService()),
        'Reset Your Password',
      ),
    ];

    for (final (screen, outsideText) in screens) {
      await tester.pumpWidget(MaterialApp(theme: AppTheme.light, home: screen));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(TextFormField).first);
      await tester.pump();
      final fieldFocus = FocusManager.instance.primaryFocus!;
      expect(fieldFocus.hasFocus, isTrue);

      await tester.tap(find.text(outsideText));
      await tester.pump();
      expect(fieldFocus.hasFocus, isFalse);
      expect(tester.testTextInput.isVisible, isFalse);
    }
  });

  testWidgets('Login password visibility icon still works while focused', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: LoginScreen(authService: _TestAuthService()),
      ),
    );
    await tester.pumpAndSettle();

    final passwordField = find.byType(TextFormField).at(1);
    await tester.tap(passwordField);
    await tester.pump();
    final fieldFocus = FocusManager.instance.primaryFocus!;

    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();

    expect(
      tester.widget<EditableText>(find.byType(EditableText).at(1)).obscureText,
      isFalse,
    );
    expect(fieldFocus.hasFocus, isTrue);
  });

  testWidgets('Auth buttons and links still respond after focusing a field', (
    WidgetTester tester,
  ) async {
    Widget loginScreen() => MaterialApp(
      key: UniqueKey(),
      theme: AppTheme.light,
      home: LoginScreen(authService: _TestAuthService()),
    );

    await tester.pumpWidget(loginScreen());
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextFormField).first);
    await tester.pump();
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Email address is required.'), findsOneWidget);

    await tester.tap(find.byType(TextFormField).first);
    await tester.pump();
    await tester.tap(find.text('Forgot your password?'));
    await tester.pumpAndSettle();
    expect(find.text('Reset Your Password'), findsOneWidget);

    await tester.pumpWidget(loginScreen());
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextFormField).first);
    await tester.pump();
    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();
    expect(find.text('Create Account'), findsOneWidget);
  });

  testWidgets('My Tasks routes to login after the splash screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(MyApp(authService: _TestAuthService()));
    await tester.pump();
    expect(find.byKey(const ValueKey('splash-illustration')), findsOneWidget);
    expect(find.byType(NotificationBellIcon), findsNothing);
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
      Task(
        id: 'active',
        title: 'Active task',
        description: 'Needs finishing',
        isCompleted: false,
        createdAt: null,
        dueDate: DateTime(2026, 12, 28),
        priority: TaskPriority.high,
        category: 'Security',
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

    expect(find.byType(NotificationBellIcon), findsOneWidget);
    expect(find.text('Active Tasks'), findsOneWidget);
    expect(find.textContaining('1 remaining'), findsOneWidget);
    expect(find.text('Active task'), findsOneWidget);
    expect(find.text('Completed task'), findsNothing);
    expect(find.text('Due Dec 28'), findsOneWidget);
    expect(find.text('High Priority'), findsOneWidget);
    expect(find.text('Security'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'finishing');
    await tester.pumpAndSettle();
    expect(find.text('Active task'), findsOneWidget);
    expect(find.text('Completed task'), findsNothing);
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Completed'));
    await tester.pumpAndSettle();

    expect(find.byType(NotificationBellIcon), findsOneWidget);
    expect(find.text('Completed task'), findsOneWidget);
    expect(find.text('Active task'), findsNothing);
  });

  testWidgets('Tapping outside task search clears focus', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: HomeScreen(
          authService: _TestAuthService(),
          taskService: _FakeTaskService([]),
          loginScreenBuilder: (_) => const SizedBox.shrink(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final searchFinder = find.byType(TextField);
    await tester.tap(searchFinder);
    await tester.pump();
    final searchField = tester.widget<TextField>(searchFinder);
    expect(searchField.focusNode!.hasFocus, isTrue);

    await tester.tap(find.text('Active Tasks'));
    await tester.pump();
    expect(searchField.focusNode!.hasFocus, isFalse);
    expect(tester.testTextInput.isVisible, isFalse);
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

    expect(find.byType(NotificationBellIcon), findsOneWidget);

    expect(find.text('Test User'), findsOneWidget);
    expect(find.text('test@example.com'), findsOneWidget);
    expect(find.text('N'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('profile-avatar-initial')),
      findsOneWidget,
    );
    final identityCardCenter = tester.getCenter(
      find.byKey(const ValueKey('profile-identity-card')),
    );
    final avatarCenter = tester.getCenter(
      find.byKey(const ValueKey('profile-avatar-frame')),
    );
    expect(
      tester.getSize(find.byKey(const ValueKey('profile-avatar-frame'))).width,
      98,
    );
    expect((avatarCenter.dx - identityCardCenter.dx).abs(), lessThan(1));
    final avatarBottom = tester
        .getRect(find.byKey(const ValueKey('profile-avatar-frame')))
        .bottom;
    final nameTop = tester.getRect(find.text('Test User')).top;
    expect(nameTop - avatarBottom, greaterThan(0));
    expect(nameTop - avatarBottom, lessThan(30));
    expect(
      (tester.getCenter(find.text('Test User')).dx - identityCardCenter.dx)
          .abs(),
      lessThan(1),
    );
    expect(
      (tester.getCenter(find.text('test@example.com')).dx -
              identityCardCenter.dx)
          .abs(),
      lessThan(1),
    );
    expect(
      tester
          .getSize(find.byKey(const ValueKey('profile-accent-underline')))
          .width,
      48,
    );
    final logoutButton = tester.widget<Container>(
      find.byKey(const ValueKey('profile-logout-button')),
    );
    expect(
      (logoutButton.decoration! as BoxDecoration).color,
      AppColors.surface,
    );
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

  testWidgets('New and Edit Task screens show the shared bell icon', (
    WidgetTester tester,
  ) async {
    final taskService = _FakeTaskService([]);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: TaskFormScreen(taskService: taskService),
      ),
    );
    expect(find.byType(NotificationBellIcon), findsOneWidget);
    expect(
      find.byKey(const ValueKey('notification-bell-icon')),
      findsOneWidget,
    );
    final backButton = find.byTooltip('Back to tasks');
    final headerTop = tester.getTopLeft(backButton);
    expect(
      find.ancestor(
        of: backButton,
        matching: find.byType(SingleChildScrollView),
      ),
      findsNothing,
    );

    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(backButton), headerTop);

    tester.view.viewInsets = const FakeViewPadding(bottom: 280);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(backButton), headerTop);
    tester.view.resetViewInsets();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: TaskFormScreen(
          taskService: taskService,
          task: const Task(
            id: 'edit',
            title: 'Edit me',
            description: '',
            isCompleted: false,
            createdAt: null,
          ),
        ),
      ),
    );
    expect(find.byType(NotificationBellIcon), findsOneWidget);
    expect(find.text('Edit Task'), findsOneWidget);
  });
}

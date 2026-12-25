import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_app/firebase_options.dart';
import 'package:task_app/screens/splash_screen.dart';
import 'package:task_app/services/auth_service.dart';
import 'package:task_app/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.authService});

  final AuthService? authService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Tasks',
      theme: AppTheme.light,
      home: SplashScreen(authService: authService),
      debugShowCheckedModeBanner: false,
    );
  }
}

import 'package:flutter/material.dart';
import 'app/theme/app_theme.dart';
import 'features/splash/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BrickBreakerXApp());
}

class BrickBreakerXApp extends StatelessWidget {
  const BrickBreakerXApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BRICK BREAKER X',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const SplashScreen(),
    );
  }
}

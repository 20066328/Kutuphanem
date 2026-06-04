import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'theme/theme.dart';
import 'theme/theme_provider.dart';
import 'services/auth_service.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: const KutuphanemApp(),
    ),
  );
}

class KutuphanemApp extends StatelessWidget {
  const KutuphanemApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kütüphanem',
      debugShowCheckedModeBanner: false,

      // DİNAMİK TEMA KONTROLÜ
      themeMode: context.watch<ThemeProvider>().isDarkMode ? ThemeMode.dark : ThemeMode.light,

      // BEYAZ TEMA FONT DÜZELTMESİ (Aydınlık modda karanlık modun efsane fontunu kullanır)
      theme: ThemeData.light().copyWith(
        textTheme: AppTheme.darkTheme.textTheme,
      ),

      // KARANLIK TEMA
      darkTheme: AppTheme.darkTheme,

      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthService>(
      builder: (context, authService, child) {
        if (authService.user != null) {
          return const HomeScreen();
        }
        return const LoginScreen();
      },
    );
  }
}
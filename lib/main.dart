import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/weather_provider.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'services/auth_service.dart';
import 'widgets/glass_box.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AuthService.initFirebase();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUser = AuthService.currentUser;
    final initialUserName = (currentUser?.displayName != null &&
            currentUser!.displayName!.trim().isNotEmpty)
        ? currentUser.displayName!
        : (currentUser?.email?.split('@').first ?? 'Pengguna');

    return ChangeNotifierProvider(
      create: (context) => WeatherProvider(),
      child: MaterialApp(
        title: 'Sportify',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          colorScheme: const ColorScheme.dark(
            primary: GlassTheme.dustyLavender,
            onPrimary: GlassTheme.obsidianBg,
            secondary: GlassTheme.softMauve,
            onSecondary: GlassTheme.obsidianBg,
            surface: GlassTheme.deepSurface,
            onSurface: GlassTheme.pearlWhite,
          ),
          scaffoldBackgroundColor: GlassTheme.obsidianBg,
          appBarTheme: const AppBarTheme(
            elevation: 0,
            centerTitle: true,
            backgroundColor: Colors.transparent,
            foregroundColor: GlassTheme.pearlWhite,
            titleTextStyle: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: GlassTheme.pearlWhite,
              letterSpacing: 0.3,
            ),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4B2840),
              foregroundColor: GlassTheme.pearlWhite,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              textStyle: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
          ),
        ),
        home: currentUser != null
            ? HomeScreen(userName: initialUserName)
            : const LoginScreen(),
      ),
    );
  }
}

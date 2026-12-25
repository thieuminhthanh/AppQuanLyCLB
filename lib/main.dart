import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/constants/seed_data.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/club_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell.dart';
import 'services/api_service.dart';
import 'services/notification_service.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storageService = StorageService();
  final apiService = ApiService();
  final notificationService = NotificationService();
  await notificationService.init();

  final themeProvider = ThemeProvider(storageService);
  final authProvider = AuthProvider(storageService);
  final clubProvider = ClubProvider(
    apiService,
    storageService,
    notificationService,
  );

  await Future.wait([
    themeProvider.load(),
    authProvider.load(),
    clubProvider.loadLocal(),
  ]);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: themeProvider),
        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider.value(value: clubProvider),
      ],
      child: const HumgItClubApp(),
    ),
  );
}

class HumgItClubApp extends StatelessWidget {
  const HumgItClubApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final authProvider = context.watch<AuthProvider>();

    return MaterialApp(
      title: SeedData.clubFullName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.themeMode,
      home: authProvider.isLoggedIn ? const MainShell() : const LoginScreen(),
    );
  }
}

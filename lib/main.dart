import 'package:flutter/material.dart';
import 'package:motivationapp/features/authentication/provider/auth_provide.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'core/providers/theme_provider.dart';
import 'core/backend/firebase_service.dart';
import 'features/habits/presentation/providers/habit_provider.dart';
import 'features/points/domain/services/daily_reset_service.dart';
import 'features/points/presentation/providers/points_provider.dart';
import 'features/rewards/presentation/providers/reward_provider.dart';
import 'features/motivation/presentation/providers/motivation_provider.dart';
import 'features/leaderboard/presentation/providers/leaderboard_provider.dart';
import 'features/splash/presentation/pages/splash_page.dart';
import 'injection_container.dart' as di;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await FirebaseService.initialize();

  // Dependency Injection setup
  await di.init();

  // Daily Reset Service
  // We can just retrieve it to trigger the check
  final dailyResetService = di.sl<DailyResetService>();
  await dailyResetService.checkAndRunDailyCalculation();

  runApp(const MotivationApp());
}

class MotivationApp extends StatelessWidget {
  const MotivationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => di.sl<HabitProvider>()),
        ChangeNotifierProvider.value(value: di.sl<PointsProvider>()),
        ChangeNotifierProvider(create: (_) => di.sl<RewardProvider>()),
        ChangeNotifierProvider(create: (_) => di.sl<MotivationProvider>()),
        ChangeNotifierProvider(create: (_) => di.sl<ThemeProvider>()),
        ChangeNotifierProvider(create: (_) => di.sl<AuthProvider>()),
        ChangeNotifierProvider(create: (_) => di.sl<LeaderboardProvider>()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'Motivation App',
            debugShowCheckedModeBanner: false,
            themeMode: themeProvider.themeMode,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            home: const SplashPage(),
          );
        },
      ),
    );
  }
}

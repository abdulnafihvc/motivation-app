import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'features/habits/data/datasources/habit_local_data_source.dart';
import 'features/habits/data/repositories/habit_repository_impl.dart';
import 'features/habits/domain/repositories/habit_repository.dart';
import 'features/habits/domain/services/coin_calculation_service.dart';
import 'features/habits/presentation/providers/habit_provider.dart';
import 'features/points/domain/services/daily_reset_service.dart';
import 'features/points/presentation/providers/points_provider.dart';
import 'features/rewards/data/repositories/reward_repository_impl.dart';
import 'features/rewards/domain/repositories/reward_repository.dart';
import 'features/rewards/presentation/providers/reward_provider.dart';
import 'features/motivation/presentation/providers/motivation_provider.dart';
import 'features/motivation/domain/repositories/motivation_repository.dart';
import 'features/motivation/data/repositories/motivation_repository_impl.dart';
import 'features/authentication/provider/auth_provide.dart';
import 'features/leaderboard/domain/repositories/leaderboard_repository.dart';
import 'features/leaderboard/data/repositories/leaderboard_repository_impl.dart';
import 'features/leaderboard/presentation/providers/leaderboard_provider.dart';
import 'features/seasons/domain/services/season_service.dart';
import 'core/providers/theme_provider.dart';

final sl = GetIt.instance; // Service Locator

Future<void> init() async {
  //! External
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);

  //! Features - Habits
  // Provider
  sl.registerFactory(() => HabitProvider(
        repository: sl(),
        dailyResetService: sl(),
        coinCalculationService: sl(),
      ));
  // Repository
  sl.registerLazySingleton<HabitRepository>(
    () => HabitRepositoryImpl(localDataSource: sl()),
  );
  // Data Source
  sl.registerLazySingleton<HabitLocalDataSource>(
    () => HabitLocalDataSourceImpl(sharedPreferences: sl()),
  );

  //! Features - Points
  // Provider (Singleton because it holds global user state and is accessed by Services)
  sl.registerLazySingleton(() => PointsProvider(prefs: sl()));

  //! Features - Rewards
  // Provider
  sl.registerFactory(
    () => RewardProvider(repository: sl(), pointsProvider: sl()),
  );
  // Repository
  sl.registerLazySingleton<RewardRepository>(
    () => RewardRepositoryImpl(prefs: sl()),
  );

  //! Features - Motivation
  // Provider
  sl.registerFactory(() => MotivationProvider(repository: sl()));
  // Repository
  sl.registerLazySingleton<MotivationRepository>(
    () => MotivationRepositoryImpl(prefs: sl()),
  );

  //! Features - Authentication
  // Provider
  sl.registerFactory(() => AuthProvider(sharedPreferences: sl()));

  //! Features - Leaderboard
  // Provider
  sl.registerFactory(() => LeaderboardProvider(
        repository: sl(),
        habitProvider: sl(),
        pointsProvider: sl(),
      ));
  // Repository
  sl.registerLazySingleton<LeaderboardRepository>(
    () => LeaderboardRepositoryImpl(prefs: sl()),
  );

  //! Core / Services
  sl.registerFactory(() => ThemeProvider(sharedPreferences: sl()));

  // Coin Calculation Service
  sl.registerLazySingleton(() => CoinCalculationService());

  // Season Service
  sl.registerLazySingleton(() => SeasonService(prefs: sl()));

  sl.registerLazySingleton(
    () => DailyResetService(
      habitRepository: sl(),
      pointsProvider: sl(),
      coinCalculationService: sl(),
    ),
  );
}

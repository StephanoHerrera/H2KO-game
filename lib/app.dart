import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:h2ko_game/core/config/supabase_config.dart';
import 'package:h2ko_game/core/theme/app_theme.dart';

import 'package:h2ko_game/data/repositories/auth_repository.dart';
import 'package:h2ko_game/data/repositories/intake_repository.dart';
import 'package:h2ko_game/data/repositories/game_repository.dart';
import 'package:h2ko_game/data/repositories/mascot_repository.dart';
import 'package:h2ko_game/data/repositories/mission_repository.dart';
import 'package:h2ko_game/data/repositories/friend_repository.dart';
import 'package:h2ko_game/data/repositories/leaderboard_repository.dart';
import 'package:h2ko_game/data/repositories/shop_repository.dart';
import 'package:h2ko_game/data/repositories/achievement_repository.dart';

import 'package:h2ko_game/presentation/blocs/auth/auth_bloc.dart';
import 'package:h2ko_game/presentation/blocs/game/game_bloc.dart';
import 'package:h2ko_game/presentation/blocs/mascot/mascot_bloc.dart';
import 'package:h2ko_game/presentation/blocs/mission/mission_bloc.dart';
import 'package:h2ko_game/presentation/blocs/friend/friend_bloc.dart';
import 'package:h2ko_game/presentation/blocs/leaderboard/leaderboard_bloc.dart';
import 'package:h2ko_game/presentation/blocs/shop/shop_bloc.dart';

import 'package:h2ko_game/presentation/screens/splash/splash_screen.dart';
import 'package:h2ko_game/presentation/screens/auth/login_screen.dart';
import 'package:h2ko_game/presentation/screens/home/home_screen.dart';

class H2KOApp extends StatelessWidget {
  const H2KOApp({super.key});

  @override
  Widget build(BuildContext context) {
    final client = SupabaseConfig.client;

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (_) => AuthRepository(client)),
        RepositoryProvider(create: (_) => IntakeRepository(client)),
        RepositoryProvider(create: (_) => GameRepository(client)),
        RepositoryProvider(create: (_) => MascotRepository(client)),
        RepositoryProvider(create: (_) => MissionRepository(client)),
        RepositoryProvider(create: (_) => FriendRepository(client)),
        RepositoryProvider(create: (_) => LeaderboardRepository(client)),
        RepositoryProvider(create: (_) => ShopRepository(client)),
        RepositoryProvider(create: (_) => AchievementRepository(client)),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (ctx) => AuthBloc(
              authRepository: ctx.read<AuthRepository>(),
            )..add(AuthCheckRequested()),
          ),
        ],
        child: MaterialApp(
          title: 'H2KO',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.dark,
          home: BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              if (state is AuthInitial || state is AuthLoading) {
                return const SplashScreen();
              }
              if (state is AuthAuthenticated) {
                return _AuthenticatedShell(profile: state.profile);
              }
              return const LoginScreen();
            },
          ),
        ),
      ),
    );
  }
}

class _AuthenticatedShell extends StatelessWidget {
  final dynamic profile;
  const _AuthenticatedShell({required this.profile});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (ctx) => GameBloc(
            gameRepository: ctx.read<GameRepository>(),
            intakeRepository: ctx.read<IntakeRepository>(),
            achievementRepository: ctx.read<AchievementRepository>(),
            dailyGoalMl: profile.dailyGoalMl,
          )..add(GameLoadRequested()),
        ),
        BlocProvider(
          create: (ctx) => MascotBloc(
            mascotRepository: ctx.read<MascotRepository>(),
          ),
        ),
        BlocProvider(
          create: (ctx) => MissionBloc(
            missionRepository: ctx.read<MissionRepository>(),
          )..add(MissionLoadRequested()),
        ),
        BlocProvider(
          create: (ctx) => FriendBloc(
            friendRepository: ctx.read<FriendRepository>(),
          ),
        ),
        BlocProvider(
          create: (ctx) => LeaderboardBloc(
            leaderboardRepository: ctx.read<LeaderboardRepository>(),
          )..add(LeaderboardLoadRequested()),
        ),
        BlocProvider(
          create: (ctx) => ShopBloc(
            shopRepository: ctx.read<ShopRepository>(),
          )..add(ShopLoadRequested()),
        ),
      ],
      child: const HomeScreen(),
    );
  }
}

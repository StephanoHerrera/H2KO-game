import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:h2ko_game/data/models/game_state.dart';
import 'package:h2ko_game/data/models/water_intake.dart';
import 'package:h2ko_game/data/repositories/game_repository.dart';
import 'package:h2ko_game/data/repositories/intake_repository.dart';
import 'package:h2ko_game/data/repositories/achievement_repository.dart';
import 'package:h2ko_game/core/services/xp_service.dart';
import 'package:h2ko_game/core/services/streak_service.dart';

// Events
abstract class GameEvent extends Equatable {
  const GameEvent();
  @override
  List<Object?> get props => [];
}

class GameLoadRequested extends GameEvent {}
class GameIntakeRecorded extends GameEvent {
  final int amountMl;
  const GameIntakeRecorded(this.amountMl);
  @override
  List<Object?> get props => [amountMl];
}
class GameFreezeUsed extends GameEvent {}

// States
abstract class GameBlocState extends Equatable {
  const GameBlocState();
  @override
  List<Object?> get props => [];
}

class GameInitial extends GameBlocState {}
class GameLoading extends GameBlocState {}
class GameReady extends GameBlocState {
  final GameState gameState;
  final List<WaterIntake> todayIntakes;
  final int todayTotal;
  final int dailyGoalMl;
  final Set<String> unlockedAchievementIds;
  final bool justLeveledUp;
  final int previousLevel;
  
  const GameReady({
    required this.gameState,
    required this.todayIntakes,
    required this.todayTotal,
    required this.dailyGoalMl,
    required this.unlockedAchievementIds,
    this.justLeveledUp = false,
    this.previousLevel = 1,
  });
  
  @override
  List<Object?> get props => [gameState, todayIntakes, todayTotal, dailyGoalMl, unlockedAchievementIds, justLeveledUp];
}
class GameError extends GameBlocState {
  final String message;
  const GameError(this.message);
  @override
  List<Object?> get props => [message];
}

// BLoC
class GameBloc extends Bloc<GameEvent, GameBlocState> {
  final GameRepository gameRepository;
  final IntakeRepository intakeRepository;
  final AchievementRepository achievementRepository;
  final int dailyGoalMl;

  GameBloc({
    required this.gameRepository,
    required this.intakeRepository,
    required this.achievementRepository,
    required this.dailyGoalMl,
  }) : super(GameInitial()) {
    on<GameLoadRequested>(_onLoad);
    on<GameIntakeRecorded>(_onIntake);
    on<GameFreezeUsed>(_onFreeze);
  }

  Future<void> _onLoad(GameLoadRequested event, Emitter<GameBlocState> emit) async {
    emit(GameLoading());
    try {
      final gameState = await gameRepository.getGameState();
      final todayIntakes = await intakeRepository.getTodayIntakes();
      final allIntakes = await intakeRepository.getAllIntakes();
      final unlockedIds = await achievementRepository.getUnlockedIds();
      final todayTotal = todayIntakes.fold(0, (sum, i) => sum + i.amountMl);

      final updatedState = StreakService.recalculate(
        allIntakes: allIntakes,
        dailyGoalMl: dailyGoalMl,
        current: gameState,
        now: DateTime.now(),
      );
      await gameRepository.saveGameState(updatedState);

      emit(GameReady(
        gameState: updatedState,
        todayIntakes: todayIntakes,
        todayTotal: todayTotal,
        dailyGoalMl: dailyGoalMl,
        unlockedAchievementIds: unlockedIds,
      ));
    } catch (e) {
      emit(GameError(e.toString()));
    }
  }

  Future<void> _onIntake(GameIntakeRecorded event, Emitter<GameBlocState> emit) async {
    final currentState = state;
    if (currentState is! GameReady) return;

    try {
      final intake = await intakeRepository.addIntake(event.amountMl);
      final newTodayIntakes = [intake, ...currentState.todayIntakes];
      final newTodayTotal = currentState.todayTotal + event.amountMl;
      final allIntakes = await intakeRepository.getAllIntakes();
      
      var gs = currentState.gameState;
      
      // Award intake XP
      gs = XpService.awardIntakeXp(gs);
      
      // Recalculate streak
      gs = StreakService.recalculate(
        allIntakes: allIntakes,
        dailyGoalMl: dailyGoalMl,
        current: gs,
        now: DateTime.now(),
      );

      // Check daily goal completion
      final wasCompleted = currentState.gameState.todayCompleted;
      if (gs.todayCompleted && !wasCompleted) {
        gs = XpService.awardDailyGoalXp(gs);
      }

      // Check level up
      final previousLevel = gs.level;
      gs = XpService.checkLevelUp(gs);
      final justLeveledUp = gs.level > previousLevel;

      await gameRepository.saveGameState(gs);

      emit(GameReady(
        gameState: gs,
        todayIntakes: newTodayIntakes,
        todayTotal: newTodayTotal,
        dailyGoalMl: dailyGoalMl,
        unlockedAchievementIds: currentState.unlockedAchievementIds,
        justLeveledUp: justLeveledUp,
        previousLevel: previousLevel,
      ));
    } catch (e) {
      emit(GameError(e.toString()));
    }
  }

  Future<void> _onFreeze(GameFreezeUsed event, Emitter<GameBlocState> emit) async {
    final currentState = state;
    if (currentState is! GameReady) return;

    try {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      final gs = StreakService.useFreeze(current: currentState.gameState, date: yesterday);
      await gameRepository.saveGameState(gs);

      emit(GameReady(
        gameState: gs,
        todayIntakes: currentState.todayIntakes,
        todayTotal: currentState.todayTotal,
        dailyGoalMl: currentState.dailyGoalMl,
        unlockedAchievementIds: currentState.unlockedAchievementIds,
      ));
    } catch (e) {
      emit(GameError(e.toString()));
    }
  }
}

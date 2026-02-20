import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:h2ko_game/data/models/mascot_visual_state.dart';
import 'package:h2ko_game/data/models/mascot_data.dart';
import 'package:h2ko_game/data/models/game_state.dart';
import 'package:h2ko_game/data/repositories/mascot_repository.dart';
import 'package:h2ko_game/core/services/mascot_service.dart';

// Events
abstract class MascotEvent extends Equatable {
  const MascotEvent();
  @override
  List<Object?> get props => [];
}

class MascotRefreshRequested extends MascotEvent {
  final int todayTotal;
  final int dailyGoalMl;
  final GameState gameState;
  final Set<String> unlockedAchievementIds;
  
  const MascotRefreshRequested({
    required this.todayTotal,
    required this.dailyGoalMl,
    required this.gameState,
    required this.unlockedAchievementIds,
  });
  
  @override
  List<Object?> get props => [todayTotal, dailyGoalMl, gameState, unlockedAchievementIds];
}

class MascotEquipItem extends MascotEvent {
  final String category;
  final String itemId;
  const MascotEquipItem({required this.category, required this.itemId});
  @override
  List<Object?> get props => [category, itemId];
}

// States
abstract class MascotBlocState extends Equatable {
  const MascotBlocState();
  @override
  List<Object?> get props => [];
}

class MascotInitial extends MascotBlocState {}
class MascotReady extends MascotBlocState {
  final MascotVisualState visualState;
  final MascotData mascotData;
  
  const MascotReady({required this.visualState, required this.mascotData});
  
  @override
  List<Object?> get props => [visualState, mascotData];
}

// BLoC
class MascotBloc extends Bloc<MascotEvent, MascotBlocState> {
  final MascotRepository mascotRepository;

  MascotBloc({required this.mascotRepository}) : super(MascotInitial()) {
    on<MascotRefreshRequested>(_onRefresh);
    on<MascotEquipItem>(_onEquip);
  }

  Future<void> _onRefresh(MascotRefreshRequested event, Emitter<MascotBlocState> emit) async {
    try {
      final mascotData = await mascotRepository.getMascotData();
      final visualState = MascotService.recalculate(
        todayTotal: event.todayTotal,
        dailyGoalMl: event.dailyGoalMl,
        gameState: event.gameState,
        mascotData: mascotData,
        unlockedAchievementIds: event.unlockedAchievementIds,
        now: DateTime.now(),
      );
      emit(MascotReady(visualState: visualState, mascotData: mascotData));
    } catch (_) {
      // Keep current state on error
    }
  }

  Future<void> _onEquip(MascotEquipItem event, Emitter<MascotBlocState> emit) async {
    final currentState = state;
    if (currentState is! MascotReady) return;

    try {
      final updates = <String, String>{};
      updates[event.category] = event.itemId;

      await mascotRepository.updateMascot(
        skinId: event.category == 'skin' ? event.itemId : null,
        hatId: event.category == 'hat' ? event.itemId : null,
        bgId: event.category == 'bg' ? event.itemId : null,
        effectId: event.category == 'effect' ? event.itemId : null,
      );

      final newData = currentState.mascotData.copyWith(
        skinId: event.category == 'skin' ? event.itemId : null,
        hatId: event.category == 'hat' ? event.itemId : null,
        bgId: event.category == 'bg' ? event.itemId : null,
        effectId: event.category == 'effect' ? event.itemId : null,
      );

      emit(MascotReady(
        visualState: currentState.visualState.copyWith(
          skinId: newData.skinId,
          hatId: newData.hatId,
          bgId: newData.bgId,
          effectId: newData.effectId,
        ),
        mascotData: newData,
      ));
    } catch (_) {}
  }
}

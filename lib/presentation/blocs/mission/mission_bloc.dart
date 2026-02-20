import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:h2ko_game/data/models/mission.dart';
import 'package:h2ko_game/data/repositories/mission_repository.dart';

// Events
abstract class MissionEvent extends Equatable {
  const MissionEvent();
  @override
  List<Object?> get props => [];
}

class MissionLoadRequested extends MissionEvent {}
class MissionClaimReward extends MissionEvent {
  final String userMissionId;
  const MissionClaimReward(this.userMissionId);
  @override
  List<Object?> get props => [userMissionId];
}

// States
abstract class MissionBlocState extends Equatable {
  const MissionBlocState();
  @override
  List<Object?> get props => [];
}

class MissionInitial extends MissionBlocState {}
class MissionLoading extends MissionBlocState {}
class MissionReady extends MissionBlocState {
  final List<UserMission> missions;
  final UserMission? justClaimed;
  const MissionReady({required this.missions, this.justClaimed});
  @override
  List<Object?> get props => [missions, justClaimed];
}

// BLoC
class MissionBloc extends Bloc<MissionEvent, MissionBlocState> {
  final MissionRepository missionRepository;

  MissionBloc({required this.missionRepository}) : super(MissionInitial()) {
    on<MissionLoadRequested>(_onLoad);
    on<MissionClaimReward>(_onClaim);
  }

  Future<void> _onLoad(MissionLoadRequested event, Emitter<MissionBlocState> emit) async {
    emit(MissionLoading());
    try {
      final missions = await missionRepository.getTodayMissions();
      emit(MissionReady(missions: missions));
    } catch (e) {
      emit(MissionReady(missions: const []));
    }
  }

  Future<void> _onClaim(MissionClaimReward event, Emitter<MissionBlocState> emit) async {
    final currentState = state;
    if (currentState is! MissionReady) return;
    try {
      await missionRepository.claimReward(event.userMissionId);
      final claimed = currentState.missions.firstWhere((m) => m.id == event.userMissionId);
      final updated = currentState.missions.map((m) {
        if (m.id == event.userMissionId) return m.copyWith(xpClaimed: true);
        return m;
      }).toList();
      emit(MissionReady(missions: updated, justClaimed: claimed));
    } catch (_) {}
  }
}

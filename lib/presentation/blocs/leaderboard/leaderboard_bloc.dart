import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:h2ko_game/data/models/leaderboard_entry.dart';
import 'package:h2ko_game/data/repositories/leaderboard_repository.dart';

// Events
abstract class LeaderboardEvent extends Equatable {
  const LeaderboardEvent();
  @override
  List<Object?> get props => [];
}

class LeaderboardLoadRequested extends LeaderboardEvent {}

// States
abstract class LeaderboardBlocState extends Equatable {
  const LeaderboardBlocState();
  @override
  List<Object?> get props => [];
}

class LeaderboardInitial extends LeaderboardBlocState {}
class LeaderboardLoading extends LeaderboardBlocState {}
class LeaderboardReady extends LeaderboardBlocState {
  final List<LeaderboardEntry> entries;
  const LeaderboardReady(this.entries);
  @override
  List<Object?> get props => [entries];
}

// BLoC
class LeaderboardBloc extends Bloc<LeaderboardEvent, LeaderboardBlocState> {
  final LeaderboardRepository leaderboardRepository;

  LeaderboardBloc({required this.leaderboardRepository}) : super(LeaderboardInitial()) {
    on<LeaderboardLoadRequested>(_onLoad);
  }

  Future<void> _onLoad(LeaderboardLoadRequested event, Emitter<LeaderboardBlocState> emit) async {
    emit(LeaderboardLoading());
    try {
      final entries = await leaderboardRepository.getWeeklyLeaderboard();
      emit(LeaderboardReady(entries));
    } catch (e) {
      emit(LeaderboardReady(const []));
    }
  }
}

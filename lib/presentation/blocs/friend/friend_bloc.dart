import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:h2ko_game/data/models/friendship.dart';
import 'package:h2ko_game/data/models/user_profile.dart';
import 'package:h2ko_game/data/repositories/friend_repository.dart';

// Events
abstract class FriendEvent extends Equatable {
  const FriendEvent();
  @override
  List<Object?> get props => [];
}

class FriendLoadRequested extends FriendEvent {}
class FriendSearchRequested extends FriendEvent {
  final String username;
  const FriendSearchRequested(this.username);
  @override
  List<Object?> get props => [username];
}
class FriendRequestSent extends FriendEvent {
  final String friendId;
  const FriendRequestSent(this.friendId);
  @override
  List<Object?> get props => [friendId];
}
class FriendRequestAccepted extends FriendEvent {
  final String friendshipId;
  const FriendRequestAccepted(this.friendshipId);
  @override
  List<Object?> get props => [friendshipId];
}
class FriendRemoved extends FriendEvent {
  final String friendshipId;
  const FriendRemoved(this.friendshipId);
  @override
  List<Object?> get props => [friendshipId];
}

// States
abstract class FriendBlocState extends Equatable {
  const FriendBlocState();
  @override
  List<Object?> get props => [];
}

class FriendInitial extends FriendBlocState {}
class FriendLoading extends FriendBlocState {}
class FriendReady extends FriendBlocState {
  final List<Friendship> friends;
  final List<Friendship> pendingRequests;
  final UserProfile? searchResult;
  final String? message;
  const FriendReady({required this.friends, required this.pendingRequests, this.searchResult, this.message});
  @override
  List<Object?> get props => [friends, pendingRequests, searchResult, message];
}

// BLoC
class FriendBloc extends Bloc<FriendEvent, FriendBlocState> {
  final FriendRepository friendRepository;

  FriendBloc({required this.friendRepository}) : super(FriendInitial()) {
    on<FriendLoadRequested>(_onLoad);
    on<FriendSearchRequested>(_onSearch);
    on<FriendRequestSent>(_onSendRequest);
    on<FriendRequestAccepted>(_onAccept);
    on<FriendRemoved>(_onRemove);
  }

  Future<void> _onLoad(FriendLoadRequested event, Emitter<FriendBlocState> emit) async {
    emit(FriendLoading());
    try {
      final friends = await friendRepository.getFriendships();
      final pending = await friendRepository.getPendingRequests();
      emit(FriendReady(friends: friends, pendingRequests: pending));
    } catch (e) {
      emit(FriendReady(friends: const [], pendingRequests: const [], message: e.toString()));
    }
  }

  Future<void> _onSearch(FriendSearchRequested event, Emitter<FriendBlocState> emit) async {
    final currentState = state;
    if (currentState is! FriendReady) return;
    try {
      final result = await friendRepository.searchByUsername(event.username);
      emit(FriendReady(
        friends: currentState.friends,
        pendingRequests: currentState.pendingRequests,
        searchResult: result,
        message: result == null ? 'Usuario no encontrado' : null,
      ));
    } catch (e) {
      emit(FriendReady(
        friends: currentState.friends,
        pendingRequests: currentState.pendingRequests,
        message: e.toString(),
      ));
    }
  }

  Future<void> _onSendRequest(FriendRequestSent event, Emitter<FriendBlocState> emit) async {
    final currentState = state;
    if (currentState is! FriendReady) return;
    try {
      await friendRepository.sendRequest(event.friendId);
      emit(FriendReady(
        friends: currentState.friends,
        pendingRequests: currentState.pendingRequests,
        message: 'Solicitud enviada',
      ));
    } catch (e) {
      emit(FriendReady(
        friends: currentState.friends,
        pendingRequests: currentState.pendingRequests,
        message: e.toString(),
      ));
    }
  }

  Future<void> _onAccept(FriendRequestAccepted event, Emitter<FriendBlocState> emit) async {
    try {
      await friendRepository.acceptRequest(event.friendshipId);
      add(FriendLoadRequested());
    } catch (_) {}
  }

  Future<void> _onRemove(FriendRemoved event, Emitter<FriendBlocState> emit) async {
    try {
      await friendRepository.removeFriend(event.friendshipId);
      add(FriendLoadRequested());
    } catch (_) {}
  }
}

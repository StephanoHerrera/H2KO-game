import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:h2ko_game/data/models/shop_item.dart';
import 'package:h2ko_game/data/repositories/shop_repository.dart';

// Events
abstract class ShopEvent extends Equatable {
  const ShopEvent();
  @override
  List<Object?> get props => [];
}

class ShopLoadRequested extends ShopEvent {}
class ShopPurchaseRequested extends ShopEvent {
  final ShopItem item;
  const ShopPurchaseRequested(this.item);
  @override
  List<Object?> get props => [item];
}
class ShopEquipRequested extends ShopEvent {
  final String itemId;
  final String category;
  const ShopEquipRequested({required this.itemId, required this.category});
  @override
  List<Object?> get props => [itemId, category];
}

// States
abstract class ShopBlocState extends Equatable {
  const ShopBlocState();
  @override
  List<Object?> get props => [];
}

class ShopInitial extends ShopBlocState {}
class ShopLoading extends ShopBlocState {}
class ShopReady extends ShopBlocState {
  final List<ShopItem> items;
  final List<UserInventoryItem> inventory;
  final String? message;
  const ShopReady({required this.items, required this.inventory, this.message});
  @override
  List<Object?> get props => [items, inventory, message];
}

// BLoC
class ShopBloc extends Bloc<ShopEvent, ShopBlocState> {
  final ShopRepository shopRepository;

  ShopBloc({required this.shopRepository}) : super(ShopInitial()) {
    on<ShopLoadRequested>(_onLoad);
    on<ShopPurchaseRequested>(_onPurchase);
    on<ShopEquipRequested>(_onEquip);
  }

  Future<void> _onLoad(ShopLoadRequested event, Emitter<ShopBlocState> emit) async {
    emit(ShopLoading());
    try {
      final items = await shopRepository.getAllItems();
      final inventory = await shopRepository.getInventory();
      emit(ShopReady(items: items, inventory: inventory));
    } catch (e) {
      emit(ShopReady(items: const [], inventory: const [], message: e.toString()));
    }
  }

  Future<void> _onPurchase(ShopPurchaseRequested event, Emitter<ShopBlocState> emit) async {
    final currentState = state;
    if (currentState is! ShopReady) return;
    try {
      await shopRepository.purchaseItem(event.item.id);
      add(ShopLoadRequested());
    } catch (e) {
      emit(ShopReady(items: currentState.items, inventory: currentState.inventory, message: 'Error al comprar'));
    }
  }

  Future<void> _onEquip(ShopEquipRequested event, Emitter<ShopBlocState> emit) async {
    try {
      await shopRepository.equipItem(event.itemId, event.category);
      add(ShopLoadRequested());
    } catch (_) {}
  }
}

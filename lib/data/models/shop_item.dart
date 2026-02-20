import 'package:equatable/equatable.dart';

class ShopItem extends Equatable {
  final String id;
  final String name;
  final String category;
  final int priceCoins;
  final String previewAsset;
  final String rarity;

  const ShopItem({
    required this.id,
    required this.name,
    required this.category,
    required this.priceCoins,
    required this.previewAsset,
    this.rarity = 'common',
  });

  factory ShopItem.fromJson(Map<String, dynamic> json) => ShopItem(
        id: json['id'] as String,
        name: json['name'] as String,
        category: json['category'] as String,
        priceCoins: json['price_coins'] as int,
        previewAsset: json['preview_asset'] as String,
        rarity: json['rarity'] as String? ?? 'common',
      );

  bool get isFree => priceCoins == 0;

  @override
  List<Object?> get props => [id, name, category, priceCoins, previewAsset, rarity];
}

class UserInventoryItem extends Equatable {
  final String id;
  final String userId;
  final String itemId;
  final bool equipped;
  final DateTime purchasedAt;
  final ShopItem? item;

  const UserInventoryItem({
    required this.id,
    required this.userId,
    required this.itemId,
    this.equipped = false,
    required this.purchasedAt,
    this.item,
  });

  factory UserInventoryItem.fromJson(Map<String, dynamic> json) {
    final itemData = json['shop_items'] ?? json['item'];
    return UserInventoryItem(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      itemId: json['item_id'] as String,
      equipped: json['equipped'] as bool? ?? false,
      purchasedAt: DateTime.parse(json['purchased_at'] as String),
      item: itemData != null ? ShopItem.fromJson(itemData as Map<String, dynamic>) : null,
    );
  }

  @override
  List<Object?> get props => [id, userId, itemId, equipped, purchasedAt];
}

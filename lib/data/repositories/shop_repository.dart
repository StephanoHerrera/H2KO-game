import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:h2ko_game/data/models/shop_item.dart';

class ShopRepository {
  final SupabaseClient _client;

  ShopRepository(this._client);

  String get _userId => _client.auth.currentUser!.id;

  Future<List<ShopItem>> getAllItems() async {
    final data = await _client.from('shop_items')
        .select()
        .order('price_coins', ascending: true);
    return data.map((j) => ShopItem.fromJson(j)).toList();
  }

  Future<List<ShopItem>> getItemsByCategory(String category) async {
    final data = await _client.from('shop_items')
        .select()
        .eq('category', category)
        .order('price_coins', ascending: true);
    return data.map((j) => ShopItem.fromJson(j)).toList();
  }

  Future<List<UserInventoryItem>> getInventory() async {
    final data = await _client.from('user_inventory')
        .select('*, shop_items(*)')
        .eq('user_id', _userId);
    return data.map((j) => UserInventoryItem.fromJson(j)).toList();
  }

  Future<void> purchaseItem(String itemId) async {
    await _client.from('user_inventory').insert({
      'user_id': _userId,
      'item_id': itemId,
    });
  }

  Future<void> equipItem(String itemId, String category) async {
    // Unequip current item of same category
    final inventory = await getInventory();
    for (final inv in inventory) {
      if (inv.item?.category == category && inv.equipped) {
        await _client.from('user_inventory')
            .update({'equipped': false})
            .eq('id', inv.id);
      }
    }
    // Equip the new item
    await _client.from('user_inventory')
        .update({'equipped': true})
        .eq('user_id', _userId)
        .eq('item_id', itemId);
  }
}

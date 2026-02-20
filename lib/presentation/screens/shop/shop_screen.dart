import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:h2ko_game/core/theme/app_theme.dart';
import 'package:h2ko_game/presentation/blocs/shop/shop_bloc.dart';
import 'package:h2ko_game/presentation/blocs/game/game_bloc.dart';
import 'package:h2ko_game/data/models/shop_item.dart';

class ShopScreen extends StatelessWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 4),
              child: Text('Tienda', style: TextStyle(
                fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary,
              )),
            ),
            const TabBar(
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textSecondary,
              indicatorColor: AppColors.primary,
              tabs: [
                Tab(text: 'Skins'),
                Tab(text: 'Gorros'),
                Tab(text: 'Fondos'),
                Tab(text: 'Efectos'),
              ],
            ),
            Expanded(
              child: BlocBuilder<ShopBloc, ShopBlocState>(
                builder: (context, state) {
                  if (state is ShopLoading) {
                    return const Center(child: CircularProgressIndicator(color: AppColors.primary));
                  }
                  if (state is! ShopReady) {
                    return const Center(child: Text('Error cargando tienda',
                        style: TextStyle(color: AppColors.textSecondary)));
                  }
                  final ownedIds = state.inventory.map((i) => i.itemId).toSet();
                  return TabBarView(children: [
                    _ShopGrid(items: state.items.where((i) => i.category == 'skin').toList(), ownedIds: ownedIds),
                    _ShopGrid(items: state.items.where((i) => i.category == 'hat').toList(), ownedIds: ownedIds),
                    _ShopGrid(items: state.items.where((i) => i.category == 'bg').toList(), ownedIds: ownedIds),
                    _ShopGrid(items: state.items.where((i) => i.category == 'effect').toList(), ownedIds: ownedIds),
                  ]);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShopGrid extends StatelessWidget {
  final List<ShopItem> items;
  final Set<String> ownedIds;
  const _ShopGrid({required this.items, required this.ownedIds});

  Color _rarityColor(String rarity) {
    switch (rarity) {
      case 'rare': return AppColors.rarityRare;
      case 'epic': return AppColors.rarityEpic;
      case 'legendary': return AppColors.rarityLegendary;
      default: return AppColors.rarityCommon;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 0.85,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final owned = ownedIds.contains(item.id);
        final rColor = _rarityColor(item.rarity);
        return Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: rColor.withValues(alpha: 0.5), width: 1.5),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: owned ? () {
              context.read<ShopBloc>().add(ShopEquipRequested(itemId: item.id, category: item.category));
            } : () => _showPurchaseDialog(context, item),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: rColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(child: Icon(Icons.water_drop, size: 48, color: rColor)),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(item.name, style: const TextStyle(
                    fontWeight: FontWeight.w600, color: AppColors.textPrimary, fontSize: 13),
                    textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  if (owned)
                    const Text('Obtenido', style: TextStyle(color: AppColors.success, fontSize: 12))
                  else if (item.isFree)
                    const Text('Gratis', style: TextStyle(color: AppColors.success, fontSize: 12))
                  else
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      const Icon(Icons.monetization_on, color: AppColors.coinGold, size: 14),
                      const SizedBox(width: 2),
                      Text('${item.priceCoins}', style: const TextStyle(color: AppColors.coinGold, fontSize: 12, fontWeight: FontWeight.bold)),
                    ]),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showPurchaseDialog(BuildContext context, ShopItem item) {
    final gameState = context.read<GameBloc>().state;
    final coins = gameState is GameReady ? gameState.gameState.coins : 0;
    final canAfford = coins >= item.priceCoins;

    showDialog(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: AppColors.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(item.name, style: const TextStyle(color: AppColors.textPrimary)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.water_drop, size: 64, color: _rarityColor(item.rarity)),
        const SizedBox(height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.monetization_on, color: AppColors.coinGold, size: 20),
          const SizedBox(width: 4),
          Text('${item.priceCoins}', style: const TextStyle(color: AppColors.coinGold, fontSize: 18, fontWeight: FontWeight.bold)),
        ]),
        if (!canAfford) const Padding(
          padding: EdgeInsets.only(top: 8),
          child: Text('No tienes suficientes monedas', style: TextStyle(color: AppColors.error, fontSize: 13)),
        ),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar', style: TextStyle(color: AppColors.textSecondary))),
        ElevatedButton(
          onPressed: canAfford ? () {
            context.read<ShopBloc>().add(ShopPurchaseRequested(item));
            Navigator.pop(ctx);
          } : null,
          child: const Text('Comprar'),
        ),
      ],
    ));
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:h2ko_game/core/theme/app_theme.dart';
import 'package:h2ko_game/presentation/blocs/auth/auth_bloc.dart';
import 'package:h2ko_game/presentation/blocs/game/game_bloc.dart';
import 'package:h2ko_game/presentation/blocs/friend/friend_bloc.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),
            BlocBuilder<AuthBloc, AuthState>(
              builder: (context, authState) {
                if (authState is! AuthAuthenticated) return const SizedBox.shrink();
                final p = authState.profile;
                return Column(children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: AppColors.primary,
                    child: Text(p.displayName[0].toUpperCase(),
                        style: const TextStyle(fontSize: 32, color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 12),
                  Text(p.displayName, style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                  Text('@${p.username}', style: const TextStyle(color: AppColors.textSecondary)),
                ]);
              },
            ),
            const SizedBox(height: 24),
            BlocBuilder<GameBloc, GameBlocState>(
              builder: (context, state) {
                if (state is! GameReady) return const SizedBox.shrink();
                final gs = state.gameState;
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _StatItem(label: 'Nivel', value: '${gs.level}', color: AppColors.xpBar),
                    _StatItem(label: 'Racha', value: '${gs.currentStreak}', color: Colors.orange),
                    _StatItem(label: 'Mejor', value: '${gs.bestStreak}', color: AppColors.accent),
                    _StatItem(label: 'Logros', value: '${state.unlockedAchievementIds.length}', color: AppColors.success),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),
            _ProfileOption(icon: Icons.people, label: 'Amigos', onTap: () {
              context.read<FriendBloc>().add(FriendLoadRequested());
              _showFriendsSheet(context);
            }),
            _ProfileOption(icon: Icons.settings, label: 'Configuracion', onTap: () {}),
            _ProfileOption(icon: Icons.logout, label: 'Cerrar sesion', isDestructive: true,
              onTap: () => context.read<AuthBloc>().add(AuthSignOutRequested()),
            ),
          ],
        ),
      ),
    );
  }

  void _showFriendsSheet(BuildContext context) {
    final searchController = TextEditingController();
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (_, scrollController) => Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(
                color: AppColors.textSecondary.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(2),
              ))),
              const SizedBox(height: 16),
              const Text('Amigos', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: TextField(
                  controller: searchController,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: const InputDecoration(hintText: 'Buscar por username'),
                )),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.search, color: AppColors.primary),
                  onPressed: () {
                    if (searchController.text.isNotEmpty) {
                      context.read<FriendBloc>().add(FriendSearchRequested(searchController.text.trim()));
                    }
                  },
                ),
              ]),
              const SizedBox(height: 12),
              Expanded(
                child: BlocBuilder<FriendBloc, FriendBlocState>(
                  builder: (context, state) {
                    if (state is FriendLoading) return const Center(child: CircularProgressIndicator(color: AppColors.primary));
                    if (state is! FriendReady) return const SizedBox.shrink();
                    return ListView(
                      controller: scrollController,
                      children: [
                        if (state.searchResult != null) ...[
                          ListTile(
                            leading: const CircleAvatar(backgroundColor: AppColors.primary, child: Icon(Icons.person_add, color: Colors.white)),
                            title: Text(state.searchResult!.displayName, style: const TextStyle(color: AppColors.textPrimary)),
                            subtitle: Text('@${state.searchResult!.username}', style: const TextStyle(color: AppColors.textSecondary)),
                            trailing: IconButton(
                              icon: const Icon(Icons.person_add, color: AppColors.primary),
                              onPressed: () => context.read<FriendBloc>().add(FriendRequestSent(state.searchResult!.id)),
                            ),
                          ),
                          const Divider(color: AppColors.surfaceLight),
                        ],
                        if (state.pendingRequests.isNotEmpty) ...[
                          const Text('Solicitudes pendientes', style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.w600)),
                          ...state.pendingRequests.map((f) => ListTile(
                            title: Text(f.friend?.displayName ?? f.userId, style: const TextStyle(color: AppColors.textPrimary)),
                            trailing: IconButton(
                              icon: const Icon(Icons.check_circle, color: AppColors.success),
                              onPressed: () => context.read<FriendBloc>().add(FriendRequestAccepted(f.id)),
                            ),
                          )),
                          const Divider(color: AppColors.surfaceLight),
                        ],
                        ...state.friends.map((f) => ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppColors.surfaceLight,
                            child: Text(
                              (f.friend?.displayName ?? '?')[0].toUpperCase(),
                              style: const TextStyle(color: AppColors.textPrimary),
                            ),
                          ),
                          title: Text(f.friend?.displayName ?? 'Amigo', style: const TextStyle(color: AppColors.textPrimary)),
                          subtitle: Text('@${f.friend?.username ?? ''}', style: const TextStyle(color: AppColors.textSecondary)),
                        )),
                        if (state.message != null) Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(state.message!, style: const TextStyle(color: AppColors.textSecondary), textAlign: TextAlign.center),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _StatItem({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
      const SizedBox(height: 2),
      Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
    ]);
  }
}

class _ProfileOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;
  const _ProfileOption({required this.icon, required this.label, required this.onTap, this.isDestructive = false});

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? AppColors.error : AppColors.textPrimary;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(label, style: TextStyle(color: color)),
        trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
        onTap: onTap,
      ),
    );
  }
}

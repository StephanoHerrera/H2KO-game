import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:h2ko_game/data/models/achievement.dart';

class AchievementRepository {
  final SupabaseClient _client;

  AchievementRepository(this._client);

  String get _userId => _client.auth.currentUser!.id;

  Future<List<AchievementDefinition>> getAllDefinitions() async {
    final data = await _client.from('achievements').select();
    return data.map((j) => AchievementDefinition.fromJson(j)).toList();
  }

  Future<List<UserAchievement>> getUserAchievements() async {
    final data = await _client.from('user_achievements')
        .select('*, achievements(*)')
        .eq('user_id', _userId)
        .order('unlocked_at', ascending: false);
    return data.map((j) => UserAchievement.fromJson(j)).toList();
  }

  Future<Set<String>> getUnlockedIds() async {
    final data = await _client.from('user_achievements')
        .select('achievement_id')
        .eq('user_id', _userId);
    return data.map((j) => j['achievement_id'] as String).toSet();
  }

  Future<void> unlock(String achievementId) async {
    await _client.from('user_achievements').upsert({
      'user_id': _userId,
      'achievement_id': achievementId,
    });
  }
}

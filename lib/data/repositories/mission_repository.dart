import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:h2ko_game/data/models/mission.dart';

class MissionRepository {
  final SupabaseClient _client;

  MissionRepository(this._client);

  String get _userId => _client.auth.currentUser!.id;

  Future<List<UserMission>> getTodayMissions() async {
    final today = DateTime.now().toIso8601String().split('T').first;
    
    // Ensure daily missions are assigned
    await _client.rpc('assign_daily_missions', params: {'p_user_id': _userId});
    
    final data = await _client.from('user_missions')
        .select('*, missions(*)')
        .eq('user_id', _userId)
        .eq('assigned_date', today)
        .order('completed', ascending: true);
    return data.map((j) => UserMission.fromJson(j)).toList();
  }

  Future<void> updateProgress(String userMissionId, {required int progress, required bool completed}) async {
    await _client.from('user_missions').update({
      'progress': progress,
      'completed': completed,
    }).eq('id', userMissionId);
  }

  Future<void> claimReward(String userMissionId) async {
    await _client.from('user_missions').update({
      'xp_claimed': true,
    }).eq('id', userMissionId);
  }

  Future<int> getCompletedMissionCount() async {
    final data = await _client.from('user_missions')
        .select('id')
        .eq('user_id', _userId)
        .eq('completed', true);
    return data.length;
  }
}

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:h2ko_game/data/models/leaderboard_entry.dart';

class LeaderboardRepository {
  final SupabaseClient _client;

  LeaderboardRepository(this._client);

  String get _userId => _client.auth.currentUser!.id;

  Future<List<LeaderboardEntry>> getWeeklyLeaderboard() async {
    // Get friend IDs
    final friendRows = await _client.from('friendships')
        .select('user_id, friend_id')
        .or('user_id.eq.$_userId,friend_id.eq.$_userId')
        .eq('status', 'accepted');

    final friendIds = <String>{_userId};
    for (final row in friendRows) {
      friendIds.add(row['user_id'] as String);
      friendIds.add(row['friend_id'] as String);
    }

    final data = await _client.from('leaderboard_weekly')
        .select()
        .inFilter('user_id', friendIds.toList());

    final entries = data.map((j) => LeaderboardEntry.fromJson(j)).toList();
    entries.sort((a, b) => b.weeklyMl.compareTo(a.weeklyMl));
    return entries;
  }
}

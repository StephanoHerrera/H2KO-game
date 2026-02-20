import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:h2ko_game/data/models/game_state.dart';

class GameRepository {
  final SupabaseClient _client;

  GameRepository(this._client);

  String get _userId => _client.auth.currentUser!.id;

  Future<GameState> getGameState() async {
    final data = await _client.from('game_state')
        .select()
        .eq('user_id', _userId)
        .single();
    return GameState.fromJson(data);
  }

  Future<void> saveGameState(GameState state) async {
    await _client.from('game_state')
        .upsert(state.toJson());
  }
}

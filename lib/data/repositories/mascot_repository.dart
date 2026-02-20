import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:h2ko_game/data/models/mascot_data.dart';

class MascotRepository {
  final SupabaseClient _client;

  MascotRepository(this._client);

  String get _userId => _client.auth.currentUser!.id;

  Future<MascotData> getMascotData() async {
    final data = await _client.from('mascot')
        .select()
        .eq('user_id', _userId)
        .single();
    return MascotData.fromJson(data);
  }

  Future<void> updateMascot({String? skinId, String? hatId, String? bgId, String? effectId}) async {
    final updates = <String, dynamic>{'updated_at': DateTime.now().toUtc().toIso8601String()};
    if (skinId != null) updates['skin_id'] = skinId;
    if (hatId != null) updates['hat_id'] = hatId;
    if (bgId != null) updates['bg_id'] = bgId;
    if (effectId != null) updates['effect_id'] = effectId;
    await _client.from('mascot').update(updates).eq('user_id', _userId);
  }
}

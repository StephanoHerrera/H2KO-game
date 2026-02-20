import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:h2ko_game/data/models/water_intake.dart';

class IntakeRepository {
  final SupabaseClient _client;

  IntakeRepository(this._client);

  String get _userId => _client.auth.currentUser!.id;

  Future<List<WaterIntake>> getAllIntakes() async {
    final data = await _client.from('water_intakes')
        .select()
        .eq('user_id', _userId)
        .order('created_at', ascending: false);
    return data.map((j) => WaterIntake.fromJson(j)).toList();
  }

  Future<List<WaterIntake>> getTodayIntakes() async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day).toUtc().toIso8601String();
    final data = await _client.from('water_intakes')
        .select()
        .eq('user_id', _userId)
        .gte('created_at', startOfDay)
        .order('created_at', ascending: false);
    return data.map((j) => WaterIntake.fromJson(j)).toList();
  }

  Future<int> getTodayTotal() async {
    final intakes = await getTodayIntakes();
    return intakes.fold<int>(0, (sum, i) => sum + i.amountMl);
  }

  Future<WaterIntake> addIntake(int amountMl) async {
    final data = await _client.from('water_intakes')
        .insert({'user_id': _userId, 'amount_ml': amountMl})
        .select()
        .single();
    return WaterIntake.fromJson(data);
  }
}

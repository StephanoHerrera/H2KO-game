import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:h2ko_game/data/models/user_profile.dart';

class AuthRepository {
  final SupabaseClient _client;

  AuthRepository(this._client);

  User? get currentUser => _client.auth.currentUser;
  String? get userId => currentUser?.id;
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  Future<UserProfile?> getProfile() async {
    final uid = userId;
    if (uid == null) return null;
    final data = await _client.from('profiles').select().eq('id', uid).maybeSingle();
    if (data == null) return null;
    return UserProfile.fromJson(data);
  }

  Future<void> signUp({required String email, required String password, required String displayName}) async {
    await _client.auth.signUp(email: email, password: password, data: {'display_name': displayName});
  }

  Future<void> signIn({required String email, required String password}) async {
    await _client.auth.signInWithPassword(email: email, password: password);
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  Future<void> updateProfile({String? username, String? displayName, int? dailyGoalMl}) async {
    final uid = userId;
    if (uid == null) return;
    final updates = <String, dynamic>{};
    if (username != null) updates['username'] = username;
    if (displayName != null) updates['display_name'] = displayName;
    if (dailyGoalMl != null) updates['daily_goal_ml'] = dailyGoalMl;
    if (updates.isNotEmpty) {
      await _client.from('profiles').update(updates).eq('id', uid);
    }
  }

  Future<UserProfile?> searchByUsername(String username) async {
    final data = await _client.from('profiles').select().eq('username', username).maybeSingle();
    if (data == null) return null;
    return UserProfile.fromJson(data);
  }
}

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:h2ko_game/data/models/friendship.dart';
import 'package:h2ko_game/data/models/user_profile.dart';

class FriendRepository {
  final SupabaseClient _client;

  FriendRepository(this._client);

  String get _userId => _client.auth.currentUser!.id;

  Future<List<Friendship>> getFriendships() async {
    final data = await _client.from('friendships')
        .select('*, profiles!friendships_friend_id_fkey(*)')
        .eq('user_id', _userId)
        .eq('status', 'accepted')
        .order('created_at', ascending: false);
    
    final incoming = await _client.from('friendships')
        .select('*, profiles!friendships_user_id_fkey(*)')
        .eq('friend_id', _userId)
        .eq('status', 'accepted')
        .order('created_at', ascending: false);

    return [
      ...data.map((j) => Friendship.fromJson(j)),
      ...incoming.map((j) => Friendship.fromJson(j)),
    ];
  }

  Future<List<Friendship>> getPendingRequests() async {
    final data = await _client.from('friendships')
        .select('*, profiles!friendships_user_id_fkey(*)')
        .eq('friend_id', _userId)
        .eq('status', 'pending')
        .order('created_at', ascending: false);
    return data.map((j) => Friendship.fromJson(j)).toList();
  }

  Future<void> sendRequest(String friendId) async {
    await _client.from('friendships').insert({
      'user_id': _userId,
      'friend_id': friendId,
      'status': 'pending',
    });
  }

  Future<void> acceptRequest(String friendshipId) async {
    await _client.from('friendships').update({'status': 'accepted'}).eq('id', friendshipId);
  }

  Future<void> removeFriend(String friendshipId) async {
    await _client.from('friendships').delete().eq('id', friendshipId);
  }

  Future<UserProfile?> searchByUsername(String username) async {
    final data = await _client.from('profiles').select().ilike('username', username).maybeSingle();
    if (data == null) return null;
    return UserProfile.fromJson(data);
  }
}

import 'package:loyiha/data/models/user_profile.dart';
import 'package:loyiha/data/services/supabase_service.dart';

class ProfileRepository {
  Future<UserProfile> getProfile(String userId) async {
    try {
      final response = await SupabaseService.client
          .from('profiles')
          .select()
          .eq('id', userId)
          .single();
      return UserProfile.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }

  Future<UserProfile> updateProfile(UserProfile profile) async {
    try {
      final response = await SupabaseService.client
          .from('profiles')
          .upsert(profile.toJson())
          .select()
          .single();
      return UserProfile.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }
}

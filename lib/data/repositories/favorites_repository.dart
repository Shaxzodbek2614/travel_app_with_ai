import 'package:loyiha/data/models/destination.dart';
import 'package:loyiha/data/services/supabase_service.dart';

class FavoritesRepository {
  Future<List<Destination>> getFavorites(String userId) async {
    try {
      final response = await SupabaseService.client
          .from('favorites')
          .select('*, destinations(*)')
          .eq('user_id', userId);

      final list = response as List<dynamic>;
      return list
          .where((item) => item['destinations'] != null)
          .map((item) => Destination.fromJson(item['destinations'] as Map<String, dynamic>))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> addFavorite(String userId, String destinationId) async {
    try {
      await SupabaseService.client.from('favorites').insert({
        'user_id': userId,
        'destination_id': destinationId,
      });
    } catch (e) {
      rethrow;
    }
  }

  Future<void> removeFavorite(String userId, String destinationId) async {
    try {
      await SupabaseService.client
          .from('favorites')
          .delete()
          .eq('user_id', userId)
          .eq('destination_id', destinationId);
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> isFavorite(String userId, String destinationId) async {
    try {
      final response = await SupabaseService.client
          .from('favorites')
          .select()
          .eq('user_id', userId)
          .eq('destination_id', destinationId)
          .maybeSingle();
      return response != null;
    } catch (e) {
      rethrow;
    }
  }
}

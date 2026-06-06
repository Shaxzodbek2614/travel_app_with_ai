import 'package:loyiha/data/models/destination.dart';
import 'package:loyiha/data/services/local_storage_service.dart';
import 'package:loyiha/data/services/supabase_service.dart';

class DestinationRepository {
  Future<List<Destination>> getDestinations({int page = 0, int limit = 10}) async {
    try {
      final from = page * limit;
      final to = from + limit - 1;

      final response = await SupabaseService.client
          .from('destinations')
          .select()
          .range(from, to)
          .order('created_at', ascending: false);

      final list = (response as List<dynamic>)
          .map((item) => Destination.fromJson(item as Map<String, dynamic>))
          .toList();

      if (page == 0 && list.isNotEmpty) {
        // Cache the first page for offline availability
        await LocalStorageService.cacheDestinations(list);
      }
      return list;
    } catch (e) {
      // Offline fallback
      if (page == 0) {
        final cached = LocalStorageService.getCachedDestinations();
        if (cached.isNotEmpty) {
          return cached;
        }
      }
      rethrow;
    }
  }

  Future<Destination> getDestinationById(String id) async {
    try {
      final response = await SupabaseService.client
          .from('destinations')
          .select()
          .eq('id', id)
          .single();
      return Destination.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Destination>> searchDestinations(String query) async {
    try {
      if (query.trim().isEmpty) return [];
      final response = await SupabaseService.client
          .from('destinations')
          .select()
          .or('name.ilike.%$query%,city.ilike.%$query%,country.ilike.%$query%');
      return (response as List<dynamic>)
          .map((item) => Destination.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Destination>> getPopularDestinations() async {
    try {
      final response = await SupabaseService.client
          .from('destinations')
          .select()
          .order('rating', ascending: false)
          .limit(6);
      return (response as List<dynamic>)
          .map((item) => Destination.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      rethrow;
    }
  }
}

import 'package:loyiha/data/models/booking.dart';
import 'package:loyiha/data/services/supabase_service.dart';

class BookingRepository {
  Future<TravelBooking> createBooking(TravelBooking booking) async {
    final response = await SupabaseService.client
        .from('bookings')
        .insert(booking.toInsertJson())
        .select()
        .single();

    return TravelBooking.fromJson(response);
  }

  Future<List<TravelBooking>> getUserBookings(String userId) async {
    final response = await SupabaseService.client
        .from('bookings')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return response.map(TravelBooking.fromJson).toList();
  }
}

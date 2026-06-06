import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:loyiha/data/models/booking.dart';
import 'package:loyiha/data/repositories/booking_repository.dart';
import 'package:loyiha/data/services/supabase_service.dart';

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  return BookingRepository();
});

class BookingNotifier extends StateNotifier<AsyncValue<TravelBooking?>> {
  BookingNotifier(this._ref) : super(const AsyncData<TravelBooking?>(null));

  final Ref _ref;

  BookingRepository get _repo => _ref.read(bookingRepositoryProvider);

  Future<void> createBooking({
    required String destinationId,
    required DateTime checkInDate,
    required DateTime checkOutDate,
    required int travelers,
    required String packageType,
    required double totalPrice,
  }) async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) {
      throw Exception('You must be signed in to book a trip.');
    }

    state = const AsyncLoading<TravelBooking?>();

    try {
      final booking = TravelBooking(
        userId: userId,
        destinationId: destinationId,
        checkInDate: checkInDate,
        checkOutDate: checkOutDate,
        travelers: travelers,
        packageType: packageType,
        totalPrice: totalPrice,
      );
      final result = await _repo.createBooking(booking);
      state = AsyncData<TravelBooking?>(result);
    } catch (e, st) {
      state = AsyncError<TravelBooking?>(e, st);
      rethrow;
    }
  }
}

final bookingNotifierProvider =
    StateNotifierProvider<BookingNotifier, AsyncValue<TravelBooking?>>((ref) {
  return BookingNotifier(ref);
});

final userBookingsProvider = FutureProvider<List<TravelBooking>>((ref) async {
  final userId = SupabaseService.currentUser?.id;
  if (userId == null) return [];

  final repo = ref.watch(bookingRepositoryProvider);
  return repo.getUserBookings(userId);
});

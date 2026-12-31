import 'package:supabase_flutter/supabase_flutter.dart';
import '../config.dart';
import '../mock/mock_store.dart';
import '../models/booking.dart';

class BookingService {
  Future<void> create({
    required String tankerId,
    required String address,
    required int litres,
    required DateTime scheduledAt,
  }) async {
    if (isMock) {
      MockStore.addBooking(tankerId, address, litres, scheduledAt);
      return;
    }
    final db = Supabase.instance.client;
    // amount is calculated by the database trigger, never sent from the app.
    await db.from('bookings').insert({
      'customer_id': db.auth.currentUser!.id,
      'tanker_id': tankerId,
      'pickup_address': address,
      'litres': litres,
      'scheduled_at': scheduledAt.toUtc().toIso8601String(),
    });
  }

  Stream<List<Booking>> watchMine() {
    if (isMock) return MockStore.watch(MockStore.bookings);
    final db = Supabase.instance.client;
    return db
        .from('bookings')
        .stream(primaryKey: ['id'])
        .eq('customer_id', db.auth.currentUser!.id)
        .order('created_at', ascending: false)
        .map((rows) => rows.map(Booking.fromJson).toList());
  }

  Stream<Booking?> watchOne(String id) {
    return watchMine().map((list) => list.where((b) => b.id == id).firstOrNull);
  }

  Future<void> cancel(String id) async {
    if (isMock) {
      MockStore.setBookingStatus(id, 'cancelled');
      return;
    }
    await Supabase.instance.client.from('bookings').update({'status': 'cancelled'}).eq('id', id);
  }
}

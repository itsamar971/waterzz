import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/booking.dart';

class BookingService {
  final _db = Supabase.instance.client;

  Future<void> create({
    required String tankerId,
    required String address,
    required int litres,
    required DateTime scheduledAt,
  }) async {
    // amount is calculated by the database trigger, never sent from the app.
    await _db.from('bookings').insert({
      'customer_id': _db.auth.currentUser!.id,
      'tanker_id': tankerId,
      'pickup_address': address,
      'litres': litres,
      'scheduled_at': scheduledAt.toUtc().toIso8601String(),
    });
  }

  Future<List<Booking>> mine() async {
    final rows = await _db
        .from('bookings')
        .select()
        .eq('customer_id', _db.auth.currentUser!.id)
        .order('created_at', ascending: false);
    return rows.map(Booking.fromJson).toList();
  }

  Stream<List<Booking>> watchMine() {
    return _db
        .from('bookings')
        .stream(primaryKey: ['id'])
        .eq('customer_id', _db.auth.currentUser!.id)
        .order('created_at', ascending: false)
        .map((rows) => rows.map(Booking.fromJson).toList());
  }

  Future<void> cancel(String id) async {
    await _db.from('bookings').update({'status': 'cancelled'}).eq('id', id);
  }
}

import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config.dart';
import '../mock/mock_store.dart';
import '../models/driver_booking.dart';

class DriverService {
  static const _location = MethodChannel('app.waterzz/location');

  SupabaseClient get _db => Supabase.instance.client;

  /// The tanker this driver is assigned to by an admin, or null.
  Future<Map<String, dynamic>?> myTanker() async {
    if (isMock) return MockStore.tanker.value;
    return _db
        .from('tankers')
        .select()
        .eq('driver_id', _db.auth.currentUser!.id)
        .maybeSingle();
  }

  Future<void> setOnline(String tankerId, bool online) async {
    if (isMock) {
      MockStore.setOnline(online);
      return;
    }
    await _db
        .from('tankers')
        .update({'status': online ? 'available' : 'offline'})
        .eq('id', tankerId);
    if (online) {
      await _location.invokeMethod('start', {
        'tankerId': tankerId,
        'supabaseUrl': supabaseUrl,
        'anonKey': supabaseAnonKey,
        'accessToken': _db.auth.currentSession?.accessToken,
      });
    } else {
      await _location.invokeMethod('stop');
    }
  }

  Stream<List<DriverBooking>> watchBookings(String tankerId) {
    if (isMock) {
      return MockStore.watch(MockStore.bookings);
    }
    return _db
        .from('bookings')
        .stream(primaryKey: ['id'])
        .eq('tanker_id', tankerId)
        .order('scheduled_at', ascending: true)
        .map((rows) => rows.map(DriverBooking.fromJson).toList());
  }

  /// Live updates for one booking (used by the delivery screen).
  Stream<DriverBooking?> watchOne(String bookingId) {
    if (isMock) {
      return MockStore.watch(MockStore.bookings).map((list) => list.where((b) => b.id == bookingId).firstOrNull);
    }
    return _db
        .from('bookings')
        .stream(primaryKey: ['id'])
        .eq('id', bookingId)
        .map((rows) => rows.isEmpty ? null : DriverBooking.fromJson(rows.first));
  }

  Future<void> setStatus(String bookingId, String status) async {
    if (isMock) {
      MockStore.setStatus(bookingId, status);
      return;
    }
    await _db.from('bookings').update({'status': status}).eq('id', bookingId);
  }

  /// Total amount of delivered bookings for this driver's tanker.
  Future<double> totalEarnings(String tankerId) async {
    if (isMock) {
      return MockStore.bookings.value
          .where((b) => b.status == 'delivered')
          .fold<double>(0, (s, b) => s + b.amount);
    }
    final rows = await _db
        .from('bookings')
        .select('amount')
        .eq('tanker_id', tankerId)
        .eq('status', 'delivered');
    return rows.fold<double>(
      0,
      (sum, r) => sum + (r['amount'] as num).toDouble(),
    );
  }
}

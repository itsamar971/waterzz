import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config.dart';
import '../models/driver_booking.dart';

class DriverService {
  static const _location = MethodChannel('app.waterzz/location');
  final _db = Supabase.instance.client;

  String get _uid => _db.auth.currentUser!.id;

  /// The tanker this driver is assigned to by an admin, or null.
  Future<Map<String, dynamic>?> myTanker() async {
    return _db.from('tankers').select().eq('driver_id', _uid).maybeSingle();
  }

  Future<void> setOnline(String tankerId, bool online) async {
    await _db.from('tankers').update({'status': online ? 'available' : 'offline'}).eq('id', tankerId);
    if (online) {
      final token = _db.auth.currentSession?.accessToken;
      await _location.invokeMethod('start', {
        'tankerId': tankerId,
        'supabaseUrl': supabaseUrl,
        'anonKey': supabaseAnonKey,
        'accessToken': token,
      });
    } else {
      await _location.invokeMethod('stop');
    }
  }

  Stream<List<DriverBooking>> watchBookings(String tankerId) {
    return _db
        .from('bookings')
        .stream(primaryKey: ['id'])
        .eq('tanker_id', tankerId)
        .order('scheduled_at', ascending: true)
        .map((rows) => rows.map(DriverBooking.fromJson).toList());
  }

  Future<void> setStatus(String bookingId, String status) async {
    await _db.from('bookings').update({'status': status}).eq('id', bookingId);
  }

  /// Total amount of delivered bookings for this driver's tanker.
  Future<double> totalEarnings(String tankerId) async {
    final rows = await _db.from('bookings').select('amount').eq('tanker_id', tankerId).eq('status', 'delivered');
    return rows.fold<double>(0, (sum, r) => sum + (r['amount'] as num).toDouble());
  }
}

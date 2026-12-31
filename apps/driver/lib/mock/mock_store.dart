import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/driver_booking.dart';

/// In-memory demo data for the driver app. The demo driver owns "Tanker Alpha".
class MockStore {
  MockStore._();

  static final signedIn = ValueNotifier<bool>(false);
  static const tankerId = 't-1';

  static final tanker = ValueNotifier<Map<String, dynamic>>({
    'id': tankerId,
    'name': 'Tanker Alpha',
    'registration_no': 'KA-01-AB-1234',
    'capacity_litres': 10000,
    'price_per_litre': 2.5,
    'status': 'available',
    'current_lat': 12.9716,
    'current_lng': 77.5946,
  });

  static final bookings = ValueNotifier<List<DriverBooking>>([
    DriverBooking(
      id: 'b-1',
      pickupAddress: 'MG Road, Bengaluru',
      litres: 5000,
      amount: 12500,
      scheduledAt: DateTime.now().add(const Duration(hours: 2)),
      status: 'pending',
      pickupLat: 12.9756,
      pickupLng: 77.6067,
    ),
    DriverBooking(
      id: 'b-2',
      pickupAddress: 'HSR Layout Sector 2',
      litres: 6000,
      amount: 15000,
      scheduledAt: DateTime.now().add(const Duration(hours: 5)),
      status: 'accepted',
      pickupLat: 12.9116,
      pickupLng: 77.6389,
    ),
    DriverBooking(
      id: 'b-3',
      pickupAddress: 'Indiranagar 100 Ft Road',
      litres: 3000,
      amount: 7500,
      scheduledAt: DateTime.now().subtract(const Duration(hours: 1)),
      status: 'delivered',
      pickupLat: 12.9784,
      pickupLng: 77.6408,
    ),
  ]);

  static void setStatus(String id, String status) {
    bookings.value = [
      for (final b in bookings.value) b.id == id ? b.withStatus(status) : b,
    ];
  }

  static void setOnline(bool online) {
    tanker.value = {
      ...tanker.value,
      'status': online ? 'available' : 'offline',
    };
  }

  static Stream<T> watch<T>(ValueNotifier<T> notifier) {
    final controller = StreamController<T>();
    void emit() => controller.add(notifier.value);
    controller.onListen = emit;
    notifier.addListener(emit);
    controller.onCancel = () => notifier.removeListener(emit);
    return controller.stream;
  }
}

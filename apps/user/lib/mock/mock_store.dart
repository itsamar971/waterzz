import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/booking.dart';
import '../models/tanker.dart';

/// In-memory demo data used when no Supabase URL is configured.
class MockStore {
  MockStore._();

  static final signedIn = ValueNotifier<bool>(false);

  static final tankers = ValueNotifier<List<Tanker>>([
    const Tanker(id: 't-1', name: 'Tanker Alpha', registrationNo: 'KA-01-AB-1234', capacityLitres: 10000, pricePerLitre: 2.5, status: 'available', lat: 12.9716, lng: 77.5946),
    const Tanker(id: 't-2', name: 'Tanker Beta', registrationNo: 'KA-02-CD-5678', capacityLitres: 5000, pricePerLitre: 3, status: 'busy', lat: 12.9352, lng: 77.6245),
    const Tanker(id: 't-3', name: 'Tanker Gamma', registrationNo: 'KA-03-EF-9012', capacityLitres: 15000, pricePerLitre: 2.2, status: 'offline'),
  ]);

  static final bookings = ValueNotifier<List<Booking>>([
    Booking(id: 'b-1', tankerId: 't-2', pickupAddress: 'Koramangala 5th Block', litres: 2000, amount: 6000, scheduledAt: DateTime.now().add(const Duration(hours: 1)), status: 'on_the_way'),
    Booking(id: 'b-2', tankerId: 't-1', pickupAddress: 'MG Road, Bengaluru', litres: 5000, amount: 12500, scheduledAt: DateTime.now().add(const Duration(hours: 2)), status: 'pending'),
    Booking(id: 'b-3', tankerId: 't-1', pickupAddress: 'Indiranagar 100 Ft Road', litres: 3000, amount: 7500, scheduledAt: DateTime.now().subtract(const Duration(hours: 1)), status: 'delivered'),
  ]);

  static String? get currentUserEmail => signedIn.value ? 'demo@waterzz.test' : null;

  static void addBooking(String tankerId, String address, int litres, DateTime when) {
    final tanker = tankers.value.firstWhere((t) => t.id == tankerId);
    bookings.value = [
      Booking(id: 'b-${DateTime.now().microsecondsSinceEpoch}', tankerId: tankerId, pickupAddress: address, litres: litres,
          amount: double.parse((litres * tanker.pricePerLitre).toStringAsFixed(2)), scheduledAt: when, status: 'pending'),
      ...bookings.value,
    ];
  }

  static void setBookingStatus(String id, String status) {
    bookings.value = [for (final b in bookings.value) b.id == id ? b.withStatus(status) : b];
  }

  /// Emits the current value and every later change.
  static Stream<T> watch<T>(ValueNotifier<T> notifier) {
    final controller = StreamController<T>();
    void emit() => controller.add(notifier.value);
    controller.onListen = emit;
    notifier.addListener(emit);
    controller.onCancel = () => notifier.removeListener(emit);
    return controller.stream;
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:waterzz_user/models/booking.dart';
import 'package:waterzz_user/models/tanker.dart';

void main() {
  test('Tanker parses a Supabase row', () {
    final t = Tanker.fromJson({
      'id': '1', 'name': 'Tanker A', 'registration_no': 'KA01', 'capacity_litres': 10000,
      'price_per_litre': 0.5, 'status': 'available', 'current_lat': null, 'current_lng': null,
    });
    expect(t.capacityLitres, 10000);
    expect(t.pricePerLitre, 0.5);
    expect(t.lat, isNull);
  });

  test('Only pending bookings can be cancelled', () {
    Booking b(String status) => Booking(
          id: '1', tankerId: '2', pickupAddress: 'x', litres: 1000, amount: 500,
          scheduledAt: DateTime(2027), status: status,
        );
    expect(b('pending').canCancel, isTrue);
    expect(b('on_the_way').canCancel, isFalse);
  });
}

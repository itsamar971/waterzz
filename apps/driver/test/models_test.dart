import 'package:flutter_test/flutter_test.dart';
import 'package:waterzz_driver/models/driver_booking.dart';

void main() {
  DriverBooking b(String status) => DriverBooking(
    id: '1',
    pickupAddress: 'x',
    litres: 1000,
    amount: 500,
    scheduledAt: DateTime(2027),
    status: status,
  );

  test('Driver moves a booking through each step in order', () {
    expect(b('pending').nextStatus, 'accepted');
    expect(b('accepted').nextStatus, 'on_the_way');
    expect(b('on_the_way').nextStatus, 'arrived');
    expect(b('arrived').nextStatus, 'delivered');
    expect(b('delivered').nextStatus, isNull);
  });
}

class DriverBooking {
  final String id;
  final String pickupAddress;
  final int litres;
  final double amount;
  final DateTime scheduledAt;
  final String status;

  const DriverBooking({
    required this.id,
    required this.pickupAddress,
    required this.litres,
    required this.amount,
    required this.scheduledAt,
    required this.status,
  });

  /// The next status a driver can move this booking to, or null if none.
  String? get nextStatus => switch (status) {
        'pending' => 'accepted',
        'accepted' => 'on_the_way',
        'on_the_way' => 'arrived',
        'arrived' => 'delivered',
        _ => null,
      };

  factory DriverBooking.fromJson(Map<String, dynamic> j) => DriverBooking(
        id: j['id'] as String,
        pickupAddress: j['pickup_address'] as String,
        litres: (j['litres'] as num).toInt(),
        amount: (j['amount'] as num).toDouble(),
        scheduledAt: DateTime.parse(j['scheduled_at'] as String).toLocal(),
        status: j['status'] as String,
      );
}

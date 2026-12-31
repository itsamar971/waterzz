class Booking {
  final String id;
  final String tankerId;
  final String pickupAddress;
  final int litres;
  final double amount;
  final DateTime scheduledAt;
  final String status;

  const Booking({
    required this.id,
    required this.tankerId,
    required this.pickupAddress,
    required this.litres,
    required this.amount,
    required this.scheduledAt,
    required this.status,
  });

  bool get canCancel => status == 'pending';

  Booking withStatus(String newStatus) => Booking(
        id: id, tankerId: tankerId, pickupAddress: pickupAddress, litres: litres,
        amount: amount, scheduledAt: scheduledAt, status: newStatus,
      );

  factory Booking.fromJson(Map<String, dynamic> j) => Booking(
        id: j['id'] as String,
        tankerId: j['tanker_id'] as String,
        pickupAddress: j['pickup_address'] as String,
        litres: (j['litres'] as num).toInt(),
        amount: (j['amount'] as num).toDouble(),
        scheduledAt: DateTime.parse(j['scheduled_at'] as String).toLocal(),
        status: j['status'] as String,
      );
}

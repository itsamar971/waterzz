class Tanker {
  final String id;
  final String name;
  final String registrationNo;
  final int capacityLitres;
  final double pricePerLitre;
  final String status;
  final double? lat;
  final double? lng;

  const Tanker({
    required this.id,
    required this.name,
    required this.registrationNo,
    required this.capacityLitres,
    required this.pricePerLitre,
    required this.status,
    this.lat,
    this.lng,
  });

  factory Tanker.fromJson(Map<String, dynamic> j) => Tanker(
        id: j['id'] as String,
        name: j['name'] as String,
        registrationNo: j['registration_no'] as String,
        capacityLitres: (j['capacity_litres'] as num).toInt(),
        pricePerLitre: (j['price_per_litre'] as num).toDouble(),
        status: j['status'] as String,
        lat: (j['current_lat'] as num?)?.toDouble(),
        lng: (j['current_lng'] as num?)?.toDouble(),
      );
}

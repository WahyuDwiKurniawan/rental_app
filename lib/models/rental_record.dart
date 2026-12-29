/// Bentuk data sewa yang disimpan di server dan di penyimpanan lokal.
class RentalRecord {
  final String id;
  final String customerName;
  final String carId;
  final int durationDays;

  /// 'active' atau 'completed' (sesuai batasan tabel di server).
  final String status;
  final DateTime createdAt;

  const RentalRecord({
    required this.id,
    required this.customerName,
    required this.carId,
    required this.durationDays,
    required this.status,
    required this.createdAt,
  });

  RentalRecord copyWith({String? status}) => RentalRecord(
        id: id,
        customerName: customerName,
        carId: carId,
        durationDays: durationDays,
        status: status ?? this.status,
        createdAt: createdAt,
      );

  /// Dipakai untuk cache lokal dan sekaligus bentuk jawaban server.
  Map<String, dynamic> toJson() => {
        'id': id,
        'customer_name': customerName,
        'car_id': carId,
        'duration_days': durationDays,
        'status': status,
        'created_at': createdAt.toUtc().toIso8601String(),
      };

  /// Isi request ke server. user_id dan created_at diisi server sendiri.
  Map<String, dynamic> toApiJson() => {
        'id': id,
        'customer_name': customerName,
        'car_id': carId,
        'duration_days': durationDays,
        'status': status,
      };

  factory RentalRecord.fromJson(Map<String, dynamic> json) => RentalRecord(
        id: json['id'] as String,
        customerName: json['customer_name'] as String,
        carId: json['car_id'] as String,
        durationDays: (json['duration_days'] as num).toInt(),
        status: json['status'] as String,
        createdAt: DateTime.parse(json['created_at'] as String),
      );
}

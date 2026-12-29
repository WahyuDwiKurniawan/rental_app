import 'rental_record.dart';

enum PendingType { upsert, delete }

/// Satu perubahan yang sudah terjadi di perangkat tetapi belum terkirim ke server. Objek ini tidak pernah diubah; perubahan baru membuat objek baru.
class PendingOp {
  final PendingType type;
  final String id;
  final RentalRecord? record;

  const PendingOp._(this.type, this.id, this.record);

  factory PendingOp.upsert(RentalRecord record) =>
      PendingOp._(PendingType.upsert, record.id, record);

  factory PendingOp.delete(String id) =>
      PendingOp._(PendingType.delete, id, null);

  Map<String, dynamic> toJson() => {
        'type': type.name,
        'id': id,
        if (record != null) 'record': record!.toJson(),
      };

  factory PendingOp.fromJson(Map<String, dynamic> json) {
    final type = PendingType.values.byName(json['type'] as String);
    final id = json['id'] as String;
    if (type == PendingType.delete) return PendingOp.delete(id);
    return PendingOp.upsert(
        RentalRecord.fromJson(json['record'] as Map<String, dynamic>));
  }
}

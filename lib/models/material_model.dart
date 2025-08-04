class MaterialModel {
  final int id;
  final String name;
  final int quantity;
  final int zoneId; // ✅ FIX: zoneId 필드 추가
  final String location; // This is the full_path

  MaterialModel({
    required this.id,
    required this.name,
    required this.quantity,
    required this.zoneId, // ✅ FIX: 생성자에 추가
    required this.location,
  });

  factory MaterialModel.fromMap(Map<String, dynamic> map) {
    return MaterialModel(
      id: map['id'] as int,
      name: map['name'] as String,
      quantity: map['quantity'] as int,
      zoneId: map['zone_id'] as int,
      // ✅ FIX: 맵에서 zoneId를 읽어옵니다.
      location: map['location'] as String,
    );
  }
}
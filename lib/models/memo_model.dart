class MemoModel {
  final int id;
  final int materialId;
  final String content;
  final DateTime createdAt;

  MemoModel({
    required this.id,
    required this.materialId,
    required this.content,
    required this.createdAt,
  });

  factory MemoModel.fromMap(Map<String, dynamic> map) {
    return MemoModel(
      id: map['id'] as int,
      materialId: map['material_id'] as int,
      content: map['content'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
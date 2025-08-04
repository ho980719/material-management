class LocationNode {
  final int id;
  final String name;
  final int? parentId; // 부모 ID를 저장
  final List<LocationNode> children;

  LocationNode({
    required this.id,
    required this.name,
    this.parentId,
    this.children = const [],
  });

  // DB Map에서 LocationNode 객체를 만들기 위한 팩토리 생성자
  factory LocationNode.fromMap(Map<String, dynamic> map) {
    return LocationNode(
      id: map['id'],
      name: map['name'],
      parentId: map['parent_id'],
      children: [], // children은 나중에 채워넣음
    );
  }
}
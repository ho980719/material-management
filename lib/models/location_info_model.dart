/// 위치 검색 결과를 담기 위한 간단한 모델 클래스입니다.
class LocationInfo {
  final int id;
  final String fullPath;

  LocationInfo({
    required this.id,
    required this.fullPath,
  });

  factory LocationInfo.fromMap(Map<String, dynamic> map) {
    return LocationInfo(
      id: map['id'] as int,
      fullPath: map['full_path'] as String,
    );
  }
}
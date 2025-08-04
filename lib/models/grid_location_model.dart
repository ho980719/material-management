/// 위치도 그리드의 좌표를 나타내는 모델 클래스
class GridLocation {
  final String sector; // 예: 'A', 'B', ...
  final int row;      // 예: 1, 2, ...
  final int col;      // 예: 1, 2, ...

  GridLocation({required this.sector, required this.row, required this.col});

  /// 'A-8-6'과 같은 문자열로부터 GridLocation 객체를 생성합니다.
  /// 잘못된 형식일 경우 null을 반환합니다.
  static GridLocation? fromString(String locationString) {
    try {
      final parts = locationString.split('-');
      if (parts.length != 3) return null;

      final sector = parts[0].toUpperCase();
      final row = int.parse(parts[1]);
      final col = int.parse(parts[2]);

      return GridLocation(sector: sector, row: row, col: col);
    } catch (e) {
      // int.parse 실패 등 예외 발생 시
      print("Error parsing location string: $locationString, Error: $e");
      return null;
    }
  }
}
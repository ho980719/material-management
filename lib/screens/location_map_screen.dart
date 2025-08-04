import 'package:flutter/material.dart';
import '../models/grid_location_model.dart';

/// 자재의 위치를 그리드 형태로 시각적으로 보여주는 화면
class LocationMapScreen extends StatefulWidget {
  /// 하이라이트할 위치 문자열 (예: 'A-8-6')
  final String locationToHighlight;

  const LocationMapScreen({
    super.key,
    required this.locationToHighlight,
  });

  @override
  State<LocationMapScreen> createState() => _LocationMapScreenState();
}

class _LocationMapScreenState extends State<LocationMapScreen> {
  // 임시 데이터: 구역, 행, 열의 개수
  final List<String> _sectors = List.generate(
      12, (i) => String.fromCharCode('A'.codeUnitAt(0) + i)); // A-L
  final int _rowCount = 8;
  final int _colCount = 6;

  String? _selectedSector;
  GridLocation? _highlightedLocation;

  @override
  void initState() {
    super.initState();
    // 전달받은 위치 문자열을 파싱하여 초기 상태 설정
    _highlightedLocation = GridLocation.fromString(widget.locationToHighlight);
    _selectedSector = _highlightedLocation?.sector ?? _sectors.first;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('위치도'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // 1. 구역(Sector) 선택 드롭다운
            _buildSectorSelector(),
            const SizedBox(height: 20),
            // 2. 위치 그리드
            Expanded(
              child: _buildLocationGrid(),
            ),
          ],
        ),
      ),
    );
  }

  /// 구역(Sector)을 선택하는 드롭다운 위젯
  Widget _buildSectorSelector() {
    return DropdownButtonFormField<String>(
      value: _selectedSector,
      decoration: const InputDecoration(
        labelText: '구역 선택',
        border: OutlineInputBorder(),
      ),
      items: _sectors.map((String sector) {
        return DropdownMenuItem<String>(
          value: sector,
          child: Text('구역 $sector'),
        );
      }).toList(),
      onChanged: (String? newValue) {
        setState(() {
          _selectedSector = newValue;
        });
      },
    );
  }

  /// 위치를 표시하는 그리드 위젯
  Widget _buildLocationGrid() {
    return GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: _colCount, // 열의 개수
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: _rowCount * _colCount,
      itemBuilder: (context, index) {
        final row = (index ~/ _colCount) + 1;
        final col = (index % _colCount) + 1;

        // 현재 셀이 하이라이트 대상인지 확인
        final bool isHighlighted = _highlightedLocation != null &&
            _highlightedLocation!.sector == _selectedSector &&
            _highlightedLocation!.row == row &&
            _highlightedLocation!.col == col;

        return Container(
          decoration: BoxDecoration(
            color: isHighlighted ? Colors.yellow.shade200 : Colors.grey
                .shade200,
            border: Border.all(
              color: isHighlighted ? Colors.orange.shade700 : Colors.grey
                  .shade400,
              width: isHighlighted ? 2.5 : 1.0,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              '$row-$col',
              style: TextStyle(
                fontWeight: isHighlighted ? FontWeight.bold : FontWeight.normal,
                color: isHighlighted ? Colors.black : Colors.grey.shade700,
              ),
            ),
          ),
        );
      },
    );
  }
}
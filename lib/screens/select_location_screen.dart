import 'package:flutter/material.dart';
import '../models/location_info_model.dart';
import '../services/database_service.dart';
import '../utils/debouncer.dart'; // Debouncer import

/// 자재를 등록할 위치를 '검색'하여 선택하기 위한 화면입니다. (Modal Bottom Sheet 용)
class SelectLocationScreen extends StatefulWidget {
  const SelectLocationScreen({Key? key}) : super(key: key);

  @override
  State<SelectLocationScreen> createState() => _SelectLocationScreenState();
}

class _SelectLocationScreenState extends State<SelectLocationScreen> {
  final _dbService = DatabaseService();
  final _searchController = TextEditingController();
  // 500ms(0.5초)의 지연시간을 갖는 디바운서 생성
  final _debouncer = Debouncer(milliseconds: 500);

  bool _isLoading = true;
  List<LocationInfo> _allLocations = [];
  List<LocationInfo> _filteredLocations = [];

  @override
  void initState() {
    super.initState();
    _loadAllLocations();
    _searchController.addListener(() {
      // 사용자가 입력을 멈춘 후 0.5초 뒤에 _filterLocations 실행
      _debouncer.run(_filterLocations);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debouncer.dispose(); // Debouncer의 타이머도 해제
    super.dispose();
  }

  Future<void> _loadAllLocations() async {
    final maps = await _dbService.getZonesWithFullPath();
    if (!mounted) return;
    final locations = maps.map((map) => LocationInfo.fromMap(map)).toList();
    setState(() {
      _allLocations = locations;
      _filteredLocations = locations;
      _isLoading = false;
    });
  }

  void _filterLocations() {
    final query = _searchController.text.toLowerCase().trim();
    setState(() {
      _filteredLocations = _allLocations
          .where((loc) => loc.fullPath.toLowerCase().contains(query))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    // Modal Bottom Sheet에 맞게 UI 조정
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        // 전체 화면을 차지하지 않도록 mainAxisSize를 min으로 설정
        mainAxisSize: MainAxisSize.min,
        children: [
          // 상단 핸들
          Container(
            width: 40,
            height: 5,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          const SizedBox(height: 16),
          Text('위치 검색 및 선택', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          // 검색창
          TextField(
            controller: _searchController,
            autofocus: true,
            decoration: InputDecoration(
              hintText: '위치 경로 검색 (예: A-1-1)',
              prefixIcon: const Icon(Icons.search),
              border: const OutlineInputBorder(),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () => _searchController.clear(),
              )
                  : null,
            ),
          ),
          const SizedBox(height: 16),
          // 결과 목록 (Flexible로 감싸서 남은 공간만 차지하도록 함)
          Flexible(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredLocations.isEmpty
                ? const Center(child: Text('검색 결과가 없습니다.'))
                : ListView.builder(
              // 스크롤 가능한 영역이 줄어들어도 정상적으로 보이도록 shrinkWrap 설정
              shrinkWrap: true,
              itemCount: _filteredLocations.length,
              itemBuilder: (context, index) {
                final location = _filteredLocations[index];
                return ListTile(
                  leading: const Icon(Icons.location_on_outlined, color: Colors.blueGrey),
                  title: Text(location.fullPath),
                  onTap: () {
                    // 선택한 위치 정보를 이전 화면으로 반환합니다.
                    Navigator.of(context).pop(location);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
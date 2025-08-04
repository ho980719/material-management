import 'package:flutter/material.dart';
import '../models/material_model.dart';
import '../services/database_service.dart';
import '../models/grid_location_model.dart';
import 'location_map_screen.dart';
import 'add_material_screen.dart';
import 'memo_history_sheet.dart';

// 정렬 기준을 정의하는 Enum
enum SortType { dateDesc, dateAsc, nameAsc, nameDesc }

class MaterialListScreen extends StatefulWidget {
  const MaterialListScreen({super.key});

  @override
  State<MaterialListScreen> createState() => _MaterialListScreenState();
}

class _MaterialListScreenState extends State<MaterialListScreen> {
  // --- 모든 상태 변수 및 함수는 기존과 동일합니다 ---
  final DatabaseService _dbService = DatabaseService();
  final _searchController = TextEditingController();

  List<MaterialModel> _allMaterials = [];
  List<MaterialModel> _filteredMaterials = [];
  bool _isLoading = true;
  SortType _currentSortType = SortType.dateDesc;

  @override
  void initState() {
    super.initState();
    _loadMaterials();
    _searchController.addListener(_filterAndSortMaterials);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadMaterials() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final maps = await _dbService.getMaterialsWithFullPath();
      if (!mounted) return;
      _allMaterials = maps.map((map) => MaterialModel.fromMap(map)).toList();
      _filterAndSortMaterials();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('데이터를 불러오는 중 오류가 발생했습니다: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _filterAndSortMaterials() {
    List<MaterialModel> tempMaterials = List.from(_allMaterials);
    final query = _searchController.text.toLowerCase().trim();
    if (query.isNotEmpty) {
      tempMaterials = tempMaterials.where((material) {
        final nameMatch = material.name.toLowerCase().contains(query);
        final locationMatch = material.location.toLowerCase().contains(query);
        return nameMatch || locationMatch;
      }).toList();
    }
    switch (_currentSortType) {
      case SortType.dateDesc:
        tempMaterials.sort((a, b) => b.id.compareTo(a.id));
        break;
      case SortType.dateAsc:
        tempMaterials.sort((a, b) => a.id.compareTo(b.id));
        break;
      case SortType.nameAsc:
        tempMaterials.sort((a, b) => a.name.compareTo(b.name));
        break;
      case SortType.nameDesc:
        tempMaterials.sort((a, b) => b.name.compareTo(a.name));
        break;
    }
    if (mounted) {
      setState(() {
        _filteredMaterials = tempMaterials;
      });
    }
  }

  void _onSortTypeSelected(SortType selectedType) {
    setState(() {
      _currentSortType = selectedType;
    });
    _filterAndSortMaterials();
  }

  Future<void> _showMaterialFormSheet({MaterialModel? material}) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) => AddMaterialScreen(material: material),
    );
    if (result == true) {
      _loadMaterials();
    }
  }

  void _showDeleteConfirmationDialog(MaterialModel material) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('자재 삭제'),
          content: Text("'${material.name}' 자재를 정말 삭제하시겠습니까?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('취소'),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              onPressed: () async {
                await _dbService.deleteMaterial(material.id);
                Navigator.of(dialogContext).pop();
                _loadMaterials();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('자재가 삭제되었습니다.'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              },
              child: const Text('삭제'),
            ),
          ],
        );
      },
    );
  }

  void _showMemoHistorySheet(MaterialModel material) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => MemoHistorySheet(
        materialId: material.id,
        materialName: material.name,
      ),
    );
  }

  void _showLocationMap(MaterialModel material) {
    // 위치 문자열 형식이 올바른지 간단히 확인
    if (GridLocation.fromString(material.location) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("'${material.location}'은(는) 유효한 위치 형식이 아닙니다.")),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => LocationMapScreen(
          locationToHighlight: material.location,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // 검색 및 정렬 바 (기존과 동일)
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: '자재 이름 또는 위치 검색...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.grey[200],
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                PopupMenuButton<SortType>(
                  icon: const Icon(Icons.sort),
                  tooltip: '정렬',
                  onSelected: _onSortTypeSelected,
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: SortType.dateDesc, child: Text('최신순')),
                    const PopupMenuItem(value: SortType.dateAsc, child: Text('오래된순')),
                    const PopupMenuItem(value: SortType.nameAsc, child: Text('이름 오름차순')),
                    const PopupMenuItem(value: SortType.nameDesc, child: Text('이름 내림차순')),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredMaterials.isEmpty
                ? const Center(child: Text('표시할 자재가 없습니다.'))
            // ✅ FIX: LayoutBuilder를 사용하여 부모의 너비를 가져옵니다.
                : LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  // ✅ FIX: ConstrainedBox를 사용하여 DataTable의 최소 너비를 부모의 너비로 강제합니다.
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minWidth: constraints.maxWidth),
                    child: DataTable(
                      columnSpacing: 20,
                      headingRowColor: MaterialStateProperty.all(Colors.blueGrey[50]),
                      columns: const [
                        DataColumn(label: Text('품목명', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('위치', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('수량', style: TextStyle(fontWeight: FontWeight.bold)), numeric: true),
                        DataColumn(label: Text('메모', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('관리', style: TextStyle(fontWeight: FontWeight.bold))),
                      ],
                      rows: _filteredMaterials.map((material) {
                        return DataRow(
                          cells: [
                            DataCell(SizedBox(
                              width: 150,
                              child: Text(material.name, overflow: TextOverflow.ellipsis),
                            )),
                            DataCell(SizedBox(
                              width: 200,
                              child: Text(material.location, overflow: TextOverflow.ellipsis),
                            )),
                            DataCell(Text(material.quantity.toString())),
                            DataCell(IconButton(
                              icon: const Icon(Icons.note_alt_outlined, color: Colors.blue),
                              onPressed: () => _showMemoHistorySheet(material),
                            )),
                            DataCell(
                              PopupMenuButton<String>(
                                onSelected: (value) {
                                  if (value == 'edit') {
                                    _showMaterialFormSheet(material: material);
                                  } else if (value == 'delete') {
                                    _showDeleteConfirmationDialog(material);
                                  } else if (value == 'find') {
                                    _showLocationMap(material);
                                  }
                                },
                                itemBuilder: (context) => [
                                  const PopupMenuItem(value: 'edit', child: Text('수정')),
                                  const PopupMenuItem(value: 'delete', child: Text('삭제')),
                                  const PopupMenuDivider(), // 구분선 추가
                                  const PopupMenuItem(value: 'find', child: Text('위치 찾기')),
                                ],
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showMaterialFormSheet(),
        tooltip: '자재 추가',
        child: const Icon(Icons.add),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:flutter_simple_treeview/flutter_simple_treeview.dart';
import '../services/database_service.dart';
import '../models/location_model.dart';

class LocationManagementScreen extends StatefulWidget {
  const LocationManagementScreen({Key? key}) : super(key: key);

  @override
  _LocationManagementScreenState createState() => _LocationManagementScreenState();
}

class _LocationManagementScreenState extends State<LocationManagementScreen> {
  final DatabaseService _dbService = DatabaseService();
  Future<List<LocationNode>>? _locationTreeFuture;
  final TreeController _treeController = TreeController(allNodesExpanded: true);

  @override
  void initState() {
    super.initState();
    _refreshLocationTree();
  }

  /// State가 위젯 트리에서 영구적으로 제거될 때 호출됩니다.
  /// 여기서 컨트롤러 같은 리소스를 반드시 해제해야 메모리 누수와 오류를 막을 수 있습니다.
  @override
  void dispose() {
    super.dispose();
  }

  void _refreshLocationTree() {
    if (mounted) {
      setState(() {
        _locationTreeFuture = _dbService.getLocationTree();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('구역 관리'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshLocationTree,
            tooltip: '새로고침',
          ),
        ],
      ),
      body: FutureBuilder<List<LocationNode>>(
        future: _locationTreeFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('오류가 발생했습니다: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('최상위 구역을 추가해주세요.'));
          }

          final locationNodes = snapshot.data!;
          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: TreeView(
                nodes: _buildTreeNodes(locationNodes),
                treeController: _treeController,
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(),
        tooltip: '최상위 구역 추가',
        child: const Icon(Icons.add),
      ),
    );
  }

  List<TreeNode> _buildTreeNodes(List<LocationNode> locationNodes) {
    return locationNodes.map((locNode) {
      return TreeNode(
        content: Container(
          padding: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 8.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            color: Colors.grey.shade100,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                fit: FlexFit.loose,
                child: Tooltip(
                  message: locNode.name,
                  child: Text(
                    locNode.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              _buildIconButtons(locNode),
            ],
          ),
        ),
        children: locNode.children.isNotEmpty ? _buildTreeNodes(locNode.children) : [],
      );
    }).toList();
  }

  Widget _buildIconButtons(LocationNode locNode) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _actionIconButton(
          icon: Icons.add,
          tooltip: '하위 구역 추가',
          color: Colors.green,
          onTap: () => _showAddDialog(parent: locNode),
        ),
        _actionIconButton(
          icon: Icons.edit,
          tooltip: '이름 수정',
          color: Colors.blue,
          onTap: () => _showEditDialog(locNode),
        ),
        _actionIconButton(
          icon: Icons.delete,
          tooltip: '삭제',
          color: Colors.red,
          onTap: () => _showDeleteDialog(locNode),
        ),
      ],
    );
  }

  Widget _actionIconButton({
    required IconData icon,
    required String tooltip,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: IconButton(
        icon: Icon(icon, size: 20, color: color),
        tooltip: tooltip,
        onPressed: onTap,
        splashRadius: 20,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(),
        visualDensity: VisualDensity.compact,
      ),
    );
  }

  void _showAddDialog({LocationNode? parent}) {
    final TextEditingController nameController = TextEditingController();
    final String title = parent == null ? '최상위 구역 추가' : '\'${parent.name}\'의 하위 구역 추가';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(title),
          content: TextField(
            controller: nameController,
            decoration: const InputDecoration(hintText: '구역 이름 입력'),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('취소'),
            ),
            TextButton(
              onPressed: () async {
                if (nameController.text.trim().isNotEmpty) {
                  await _dbService.addLocation(
                    nameController.text.trim(),
                    parentId: parent?.id,
                  );
                  Navigator.of(context).pop();
                  _refreshLocationTree();
                }
              },
              child: const Text('추가'),
            ),
          ],
        );
      },
    );
  }

  void _showEditDialog(LocationNode node) {
    final TextEditingController nameController = TextEditingController(text: node.name);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('\'${node.name}\' 이름 수정'),
          content: TextField(
            controller: nameController,
            decoration: const InputDecoration(hintText: '새 이름 입력'),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('취소'),
            ),
            TextButton(
              onPressed: () async {
                if (nameController.text.trim().isNotEmpty) {
                  await _dbService.updateLocation(
                    node.id,
                    nameController.text.trim(),
                  );
                  Navigator.of(context).pop();
                  _refreshLocationTree();
                }
              },
              child: const Text('수정'),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteDialog(LocationNode node) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('\'${node.name}\' 삭제'),
          content: const Text('이 구역을 삭제하시겠습니까?\n하위 구역과 포함된 자재 정보가 함께 삭제됩니다.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('취소'),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              onPressed: () async {
                await _dbService.deleteLocation(node.id);
                Navigator.of(context).pop();
                _refreshLocationTree();
              },
              child: const Text('삭제'),
            ),
          ],
        );
      },
    );
  }
}
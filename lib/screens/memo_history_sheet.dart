import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/memo_model.dart';
import '../services/database_service.dart';

class MemoHistorySheet extends StatefulWidget {
  final int materialId;
  final String materialName;

  const MemoHistorySheet({
    Key? key,
    required this.materialId,
    required this.materialName,
  }) : super(key: key);

  @override
  State<MemoHistorySheet> createState() => _MemoHistorySheetState();
}

class _MemoHistorySheetState extends State<MemoHistorySheet> {
  final _dbService = DatabaseService();
  final _memoController = TextEditingController();
  late Future<List<MemoModel>> _memosFuture;

  @override
  void initState() {
    super.initState();
    _loadMemos();
  }

  void _loadMemos() {
    setState(() {
      _memosFuture = _dbService
          .getMemosForMaterial(widget.materialId)
          .then((maps) => maps.map((map) => MemoModel.fromMap(map)).toList());
    });
  }

  Future<void> _addMemo() async {
    if (_memoController.text
        .trim()
        .isEmpty) return;

    await _dbService.addMemo(widget.materialId, _memoController.text.trim());
    _memoController.clear();
    _loadMemos(); // 목록 새로고침
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery
            .of(context)
            .viewInsets
            .bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            "'${widget.materialName}' 메모",
            style: Theme
                .of(context)
                .textTheme
                .titleLarge,
            textAlign: TextAlign.center,
          ),
          const Divider(height: 24),
          Flexible(
            child: FutureBuilder<List<MemoModel>>(
              future: _memosFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('작성된 메모가 없습니다.'));
                }
                final memos = snapshot.data!;
                return ListView.builder(
                  shrinkWrap: true,
                  itemCount: memos.length,
                  itemBuilder: (context, index) {
                    final memo = memos[index];
                    return ListTile(
                      title: Text(memo.content),
                      subtitle: Text(
                        DateFormat('yyyy-MM-dd HH:mm').format(memo.createdAt),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          const Divider(height: 24),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _memoController,
                  decoration: const InputDecoration(
                    hintText: '새 메모 입력...',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.send),
                onPressed: _addMemo,
                style: IconButton.styleFrom(
                  backgroundColor: Theme
                      .of(context)
                      .primaryColor,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
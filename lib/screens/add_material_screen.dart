import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/location_info_model.dart';
import '../models/material_model.dart'; // MaterialModel import
import '../services/database_service.dart';
import 'select_location_screen.dart';

/// 새로운 자재를 등록하거나 기존 자재를 수정하는 화면입니다.
class AddMaterialScreen extends StatefulWidget {
  /// 수정 모드일 경우, 수정할 자재의 정보를 받습니다.
  /// 추가 모드일 경우, null입니다.
  final MaterialModel? material;

  const AddMaterialScreen({Key? key, this.material}) : super(key: key);

  @override
  State<AddMaterialScreen> createState() => _AddMaterialScreenState();
}

class _AddMaterialScreenState extends State<AddMaterialScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _quantityController = TextEditingController();
  final _dbService = DatabaseService();

  LocationInfo? _selectedLocation;

  // 위젯에 material 데이터가 있으면 수정 모드, 없으면 추가 모드
  bool get _isEditMode => widget.material != null;

  @override
  void initState() {
    super.initState();
    // 수정 모드일 경우, 폼에 기존 데이터를 채워넣습니다.
    if (_isEditMode) {
      _nameController.text = widget.material!.name;
      _quantityController.text = widget.material!.quantity.toString();
      _selectedLocation = LocationInfo(
        id: widget.material!.zoneId,
        fullPath: widget.material!.location,
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  /// '위치 선택' 버튼을 눌렀을 때 실행될 함수
  Future<void> _selectLocation() async {
    final result = await showModalBottomSheet<LocationInfo>(
      context: context,
      isScrollControlled: true,
      builder: (context) => const SelectLocationScreen(),
    );

    if (result != null) {
      setState(() {
        _selectedLocation = result;
      });
    }
  }

  /// '저장' 또는 '수정' 버튼을 눌렀을 때 실행될 함수
  Future<void> _saveOrUpdateMaterial() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (_selectedLocation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('자재를 등록할 위치를 선택해주세요.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      final name = _nameController.text.trim();
      final quantity = int.parse(_quantityController.text);
      final zoneId = _selectedLocation!.id;

      if (_isEditMode) {
        // 수정 모드: updateMaterial 호출
        await _dbService.updateMaterial(widget.material!.id, name, quantity, zoneId);
      } else {
        // 추가 모드: addMaterial 호출
        await _dbService.addMaterial(name, quantity, zoneId);
      }

      if (mounted) {
        final message = _isEditMode ? '자재가 성공적으로 수정되었습니다.' : '자재가 성공적으로 등록되었습니다.';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop(true); // 성공 시 true 반환
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('오류가 발생했습니다: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _isEditMode ? '자재 수정' : '자재 등록',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: '자재 이름',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.label_important_outline),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return '자재 이름을 입력해주세요.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _quantityController,
              decoration: const InputDecoration(
                labelText: '수량',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.format_list_numbered),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return '수량을 입력해주세요.';
                }
                if (int.tryParse(value) == null || int.parse(value) <= 0) {
                  return '1 이상의 유효한 수량을 입력해주세요.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _selectLocation,
              icon: const Icon(Icons.location_on_outlined),
              label: Text(
                _selectedLocation?.fullPath ?? '위치 선택',
                overflow: TextOverflow.ellipsis,
              ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(fontSize: 16),
                alignment: Alignment.centerLeft,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _saveOrUpdateMaterial,
              icon: const Icon(Icons.save_alt_outlined),
              label: Text(_isEditMode ? '수정하기' : '저장하기'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
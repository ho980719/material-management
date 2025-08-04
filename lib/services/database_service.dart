import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/location_model.dart';
import 'dart:collection';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;
  static const String _dbName = 'material_management.db';

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), _dbName);
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
  }


  // README.md에 명시된 올바른 스키마로 수정합니다.
  Future _onCreate(Database db, int version) async {
    // 1. N-Depth를 지원하는 zone 테이블 (parent_id 사용)
    await db.execute('''
      CREATE TABLE IF NOT EXISTS zone (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        parent_id INTEGER,
        UNIQUE(name, parent_id),
        FOREIGN KEY (parent_id) REFERENCES zone(id) ON DELETE CASCADE
      )
    ''');

    // 2. 자재 테이블
    await db.execute('''
      CREATE TABLE IF NOT EXISTS material (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        zone_id INTEGER NOT NULL,
        FOREIGN KEY (zone_id) REFERENCES zone(id) ON DELETE CASCADE
      )
    ''');

    // 3. 메모 히스토리 테이블 추가
    await db.execute('''
      CREATE TABLE IF NOT EXISTS memo (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        material_id INTEGER NOT NULL,
        content TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (material_id) REFERENCES material(id) ON DELETE CASCADE
      )
    ''');
  }

  // level 기반 로직을 모두 제거하고 parent_id를 사용하도록 수정
  Future<int> addLocation(String name, {int? parentId}) async {
    final db = await database;
    return await db.insert(
      'zone',
      {'name': name, 'parent_id': parentId},
      conflictAlgorithm: ConflictAlgorithm.ignore, // 중복 시 무시
    );
  }

  // level 파라미터 제거
  Future<int> updateLocation(int id, String name) async {
    final db = await database;
    return await db.update('zone', {'name': name}, where: 'id = ?', whereArgs: [id]);
  }

  // level 파라미터 제거. ON DELETE CASCADE 덕분에 하위 항목은 DB가 알아서 삭제합니다.
  Future<int> deleteLocation(int id) async {
    final db = await database;
    return await db.delete('zone', where: 'id = ?', whereArgs: [id]);
  }

  /// DB에서 모든 zone을 가져와 Flutter에서 트리 구조로 재구성하는 로직
  Future<List<LocationNode>> getLocationTree() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('zone');

    if (maps.isEmpty) {
      return [];
    }

    // 모든 노드를 ID를 키로 하는 맵에 저장하여 쉽게 찾을 수 있도록 함
    final Map<int, LocationNode> nodes = {};
    for (var map in maps) {
      final node = LocationNode.fromMap(map);
      nodes[node.id] = node;
    }

    // 루트 노드(최상위 구역)를 담을 리스트
    final List<LocationNode> rootNodes = [];

    // 각 노드를 순회하며 부모-자식 관계를 설정
    nodes.forEach((id, node) {
      if (node.parentId == null) {
        // parentId가 null이면 최상위 노드
        rootNodes.add(node);
      } else {
        // 부모 노드를 찾아 children 리스트에 현재 노드를 추가
        final parent = nodes[node.parentId];
        parent?.children.add(node);
      }
    });

    return rootNodes;
  }

  // 자재 관련 쿼리
  Future<List<Map<String, dynamic>>> getMaterialsWithFullPath() async {
    final db = await database;
    // README.md에 있는 재귀 쿼리 사용
    return await db.rawQuery('''
      WITH RECURSIVE zone_path(id, name, full_path) AS (
        SELECT id, name, name
        FROM zone
        WHERE parent_id IS NULL
        UNION ALL
        SELECT z.id, z.name, zp.full_path || ' > ' || z.name
        FROM zone z
        JOIN zone_path zp ON z.parent_id = zp.id
      )
      SELECT
        m.id,
        m.name,
        m.quantity,
        m.zone_id,
        zp.full_path AS location
      FROM material m
      JOIN zone_path zp ON m.zone_id = zp.id
      ORDER BY m.id DESC;
    ''');
  }

  /// 새로운 자재를 DB에 추가합니다.
  ///
  /// [name] 자재 이름
  /// [quantity] 자재 수량
  /// [zoneId] 자재가 속한 구역(zone)의 ID
  Future<int> addMaterial(String name, int quantity, int zoneId) async {
    final db = await database;
    return await db.insert(
      'material',
      {
        'name': name,
        'quantity': quantity,
        'zone_id': zoneId,
      },
      // 만약 동일한 데이터가 있다면 덮어쓰는 옵션 (필요에 따라 변경 가능)
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// 모든 Zone의 전체 경로를 포함한 목록을 가져옵니다. (검색용)
  Future<List<Map<String, dynamic>>> getZonesWithFullPath() async {
    final db = await database;
    // README.md의 재귀 쿼리를 응용하여 Zone 정보만 가져옵니다.
    return await db.rawQuery('''
      WITH RECURSIVE zone_path(id, name, full_path) AS (
        SELECT id, name, name
        FROM zone
        WHERE parent_id IS NULL
        UNION ALL
        SELECT z.id, z.name, zp.full_path || ' > ' || z.name
        FROM zone z
        JOIN zone_path zp ON z.parent_id = zp.id
      )
      SELECT
        id,
        full_path
      FROM zone_path
      ORDER BY full_path;
    ''');
  }

  /// 기존 자재의 정보를 수정합니다.
  Future<int> updateMaterial(int id, String name, int quantity, int zoneId) async {
    final db = await database;
    return await db.update(
      'material',
      {
        'name': name,
        'quantity': quantity,
        'zone_id': zoneId,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// 자재를 DB에서 삭제합니다.
  Future<int> deleteMaterial(int id) async {
    final db = await database;
    return await db.delete(
      'material',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // --- ⬇️ 메모 관련 메소드 추가 ⬇️ ---

  /// 특정 자재에 대한 모든 메모를 가져옵니다. (최신순)
  Future<List<Map<String, dynamic>>> getMemosForMaterial(int materialId) async {
    final db = await database;
    return await db.query(
      'memo',
      where: 'material_id = ?',
      whereArgs: [materialId],
      orderBy: 'created_at DESC',
    );
  }

  /// 새로운 메모를 추가합니다.
  Future<int> addMemo(int materialId, String content) async {
    final db = await database;
    return await db.insert('memo', {
      'material_id': materialId,
      'content': content,
      // 현재 시간을 UTC 기준으로 저장
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  /// 메모를 삭제합니다.
  Future<int> deleteMemo(int memoId) async {
    final db = await database;
    return await db.delete('memo', where: 'id = ?', whereArgs: [memoId]);
  }

  // --- ⬆️ 메모 관련 메소드 추가 완료 ⬆️ ---

  /// 데이터베이스를 완전히 삭제하고 초기 상태로 되돌립니다.
  /// 이 함수 호출 후에는 앱을 재시작하거나 화면을 새로고침해야 합니다.
  Future<void> resetDatabase() async {
    // 1. 데이터베이스 경로를 가져옵니다.
    String path = join(await getDatabasesPath(), _dbName);

    // 2. (안전장치) 현재 열려있는 데이터베이스 연결이 있다면 닫아줍니다.
    if (_database != null && _database!.isOpen) {
      await _database!.close();
    }

    // 3. sqflite의 `deleteDatabase` 함수를 이용해 파일을 삭제합니다.
    await deleteDatabase(path);

    // 4. 서비스의 `_database` 객체를 null로 만들어,
    //    다음에 `database` getter가 호출될 때 `_initDB`부터 다시 시작하도록 합니다.
    //    이 부분이 매우 중요합니다!
    _database = null;

    print("✅ 데이터베이스가 성공적으로 초기화되었습니다.");
  }
}


# 📦 Prompt Rules: 자재 위치 관리 앱 (Flutter + SQLite + 위치 N-Depth 구조 정규화)

## 🧭 프로젝트 개요
이 프로젝트는 Flutter 기반의 자재 위치 관리 앱입니다.  
사용자는 자재 정보를 등록, 수정, 삭제, 검색할 수 있으며,  
자재는 계층형 구역 구조(N Depth, 예: `A > A-1 > A-1-1`)에 저장됩니다.

---

## 🛠 기술 스택
- Flutter (Dart)
- SQLite (`sqflite` 패키지 사용)
- Android 및 iOS 지원 가능 (Android 중심 개발)

---

## 🧱 데이터베이스 설계

### ✅ 1. 위치 구조 정규화 (Zone 테이블 하나로 N-depth 지원)

```sql
CREATE TABLE IF NOT EXISTS zone (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  parent_id INTEGER,
  UNIQUE(name, parent_id),
  FOREIGN KEY (parent_id) REFERENCES zone(id) ON DELETE CASCADE
);
```

### ✅ 2. 자재 테이블 (가장 하위 zone에 귀속)

```sql
CREATE TABLE IF NOT EXISTS material (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  quantity INTEGER NOT NULL,
  zone_id INTEGER NOT NULL,
  FOREIGN KEY (zone_id) REFERENCES zone(id)
);
```

### 🧾 자재 위치 조회 쿼리 예시 (전체 경로: A > A-1 > A-1-1)

```sql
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
  zp.full_path AS location
FROM material m
JOIN zone_path zp ON m.zone_id = zp.id
ORDER BY m.id DESC;
```

---

## 🔑 주요 기능 목록

### 1. 자재 등록
- 자재 이름(name), 수량(quantity), zone 선택(N-depth 트리형태)
- 등록 후 전체 목록 표시

### 2. 자재 검색
- 자재 이름으로 검색
- 전체 경로 문자열(예: `A > A-1 > A-1-1`)로 검색

### 3. 자재 수정
- 자재 ID 기준 정보 수정 (이름, 수량, zone 변경)

### 4. 자재 삭제
- 자재 ID로 삭제

### 5. 자재 전체 목록 보기
- 위치 경로와 함께 전체 목록 조회
- 구역 클릭 시 하위 구역/자재 표시
- 엑셀 형태로 내보내기 가능 (Flutter 플러그인 활용)

### 6. 구역 관리 기능
- 구역(zone)의 추가, 수정, 삭제
- 부모 zone 선택 가능하여 n-depth까지 관리

---

## 🎨 개발 스타일 가이드

- `StatefulWidget` 또는 상태관리 라이브러리(Provider, Riverpod) 활용 권장
- DB 로직은 별도 서비스로 분리 (`sqflite` 사용)
- `Navigator`로 화면 이동
- 반응형 UI (스마트폰/태블릿 대응)
- 간단하지만 기능 중심 UI
- 에러 로그 및 콘솔 디버깅 출력 포함

---

## UI 디자인 고려 사항

- **트리 형태 zone 선택 UI** (예: 드롭다운 or 확장 리스트)
- **자재 목록은 zone 경로 포함**해서 표시
- **모든 zone은 중복되지 않는 이름을 사용하되, 같은 이름이 다른 parent_id 아래 존재 가능**

---

## 🤖 AI 응답 요구사항

- 요청 기능별 **완성된 Dart 코드** 작성
- 필요한 패키지는 `pubspec.yaml`에 추가 명시
- 주요 로직에는 **주석 포함**
- **과한 추상화 없이 실용적**인 코드 지향

---

## 💬 예시 요청

- `"A > A-1 > A-1-1" 위치에 자재 등록하는 폼 만들어줘`
- `zone 테이블만으로 N-depth 지원하는 DB 코드 짜줘`
- `전체 자재 목록에 zone 경로까지 보여주는 리스트 뷰 만들어줘`
- `트리 구조로 zone 관리할 수 있는 UI 구현해줘`
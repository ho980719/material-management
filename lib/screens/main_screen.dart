import 'package:flutter/material.dart';
import 'material_list_screen.dart';
import 'location_management_screen.dart';

/// 앱의 메인 레이아웃을 담당하는 최상위 화면입니다.
/// 좌측에 NavigationRail(고정 메뉴)을, 우측에 선택된 화면을 표시합니다.
class MainScreen extends StatefulWidget {
  const MainScreen({Key? key}) : super(key: key);

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  // NavigationRail에 의해 선택될 화면 목록
  static const List<Widget> _screens = <Widget>[
    MaterialListScreen(),
    LocationManagementScreen(),
  ];

  // 화면에 따라 변경될 AppBar 제목 목록
  static const List<String> _titles = <String>[
    '자재 목록',
    '위치 구조 관리',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
        centerTitle: true,
      ),
      body: Row(
        children: <Widget>[
          // 좌측 고정 메뉴
          NavigationRail(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (int index) {
              setState(() {
                _selectedIndex = index;
              });
            },
            labelType: NavigationRailLabelType.all,
            destinations: const <NavigationRailDestination>[
              NavigationRailDestination(
                icon: Icon(Icons.inventory_outlined),
                selectedIcon: Icon(Icons.inventory),
                label: Text('자재 목록'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.account_tree_outlined),
                selectedIcon: Icon(Icons.account_tree),
                label: Text('위치 관리'),
              ),
            ],
          ),
          const VerticalDivider(thickness: 1, width: 1),
          // 선택된 화면이 표시될 메인 컨텐츠 영역
          Expanded(
            child: _screens[_selectedIndex],
          ),
        ],
      ),
    );
  }
}
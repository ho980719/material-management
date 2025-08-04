import 'dart:async';
import 'package:flutter/foundation.dart';

/// 연속적인 이벤트를 그룹화하여 마지막 이벤트 후 일정 시간이 지나면 콜백을 실행하는 클래스입니다.
/// 검색창 입력과 같은 작업의 성능 최적화에 유용합니다.
class Debouncer {
  final int milliseconds;
  Timer? _timer;

  Debouncer({required this.milliseconds});

  void run(VoidCallback action) {
    // 기존 타이머가 있으면 취소하고 새로 시작합니다.
    if (_timer != null) {
      _timer!.cancel();
    }
    _timer = Timer(Duration(milliseconds: milliseconds), action);
  }

  void dispose() {
    _timer?.cancel();
  }
}
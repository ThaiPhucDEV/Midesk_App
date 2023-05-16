import 'dart:async';
import 'dart:ui';

class Debouncer {
  Timer? _timer;

  run(VoidCallback action, {int second = 2500}) {
    if (_timer?.isActive ?? false) _timer!.cancel();
    _timer = Timer(Duration(milliseconds: second), action);
  }

  dispose() {
    _timer?.cancel();
  }
}

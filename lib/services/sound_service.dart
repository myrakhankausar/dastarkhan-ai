import 'package:flutter/foundation.dart';

class SoundService {
  SoundService._();

  static final SoundService instance = SoundService._();

  bool _enabled = true;

  bool get enabled => _enabled;

  void setEnabled(bool enabled) {
    _enabled = enabled;
  }

  Future<void> playTap([Future<void> Function()? action]) async {
    if (!_enabled || action == null) return;
    await action();
  }

  Future<void> playSuccess([Future<void> Function()? action]) async {
    if (!_enabled || action == null) return;
    await action();
  }

  Future<void> playNotification([Future<void> Function()? action]) async {
    if (!_enabled || action == null) return;
    await action();
  }

  void debugLogBlocked(String soundType) {
    if (_enabled || !kDebugMode) return;
    debugPrint('Sound blocked: $soundType');
  }
}

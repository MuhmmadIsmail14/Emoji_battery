import 'dart:async';

import 'package:battery_plus/battery_plus.dart';
import 'package:flutter/foundation.dart';

class BatteryReading {
  const BatteryReading({required this.level, required this.state, required this.isPowerSave, required this.isFallback});
  final int level;
  final BatteryState state;
  final bool isPowerSave;
  final bool isFallback;
}

class BatterySample {
  const BatterySample(this.time, this.level);
  final DateTime time;
  final int level;
}

/// Shared, defensive wrapper around platform battery APIs.
class BatteryService extends ChangeNotifier {
  BatteryService._() {
    _samples = [
      for (var i = 7; i >= 0; i--)
        BatterySample(DateTime.now().subtract(Duration(minutes: i * 10)), (78 - i * 3).clamp(5, 100)),
    ];
    _initialize();
  }

  static final BatteryService instance = BatteryService._();
  final Battery _battery = Battery();
  BatteryReading _reading = const BatteryReading(level: 78, state: BatteryState.discharging, isPowerSave: false, isFallback: true);
  late List<BatterySample> _samples;
  StreamSubscription<BatteryState>? _subscription;
  Timer? _sampleTimer;
  bool _disposed = false;

  BatteryReading get reading => _reading;
  List<BatterySample> get samples => List.unmodifiable(_samples);

  Future<void> _initialize() async {
    await _refresh();
    try {
      _subscription = _battery.onBatteryStateChanged.listen((state) {
        _reading = BatteryReading(level: _reading.level, state: state, isPowerSave: _reading.isPowerSave, isFallback: _reading.isFallback);
        _refresh();
      }, onError: (_) {});
    } catch (_) {
      // Some platforms do not expose battery state streams.
    }
    _sampleTimer = Timer.periodic(const Duration(minutes: 2), (_) => _refresh());
  }

  Future<void> _refresh() async {
    try {
      final level = (await _battery.batteryLevel).clamp(0, 100);
      BatteryState state = _reading.state;
      bool saveMode = _reading.isPowerSave;
      try {
        state = await _battery.batteryState;
      } catch (_) {
        // Keep the latest stream state or its initial mock value.
      }
      try {
        saveMode = await _battery.isInBatterySaveMode;
      } catch (_) {
        // Power-save mode is unsupported on some platforms.
      }
      _reading = BatteryReading(level: level, state: state, isPowerSave: saveMode, isFallback: false);
      _recordSample(level);
    } catch (_) {
      // Keep the last valid reading, or the initial mock reading on unsupported devices.
    }
    if (!_disposed) notifyListeners();
  }

  void _recordSample(int level) {
    final now = DateTime.now();
    if (_samples.isNotEmpty && _samples.last.level == level && now.difference(_samples.last.time) < const Duration(minutes: 5)) return;
    _samples = [..._samples, BatterySample(now, level)];
    if (_samples.length > 48) _samples = _samples.sublist(_samples.length - 48);
  }

  @override
  void dispose() {
    _disposed = true;
    _sampleTimer?.cancel();
    _subscription?.cancel();
    super.dispose();
  }
}

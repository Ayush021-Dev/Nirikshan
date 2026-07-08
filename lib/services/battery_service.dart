import 'package:battery_plus/battery_plus.dart';

/// Thin wrapper around battery_plus — kept as its own service (rather
/// than inlined into location_service) so it can be swapped/mocked
/// independently, and so low-battery alert logic has a single place
/// to read from.
class BatteryService {
  BatteryService._();
  static final Battery _battery = Battery();

  /// Current battery level as an integer percentage (0-100).
  static Future<int> currentLevel() => _battery.batteryLevel;

  /// Stream of battery state changes (charging/discharging/full/etc).
  /// Not level itself — useful if a screen wants to react to
  /// charging state, but location_service only needs currentLevel().
  static Stream<BatteryState> get onStateChanged =>
      _battery.onBatteryStateChanged;
}
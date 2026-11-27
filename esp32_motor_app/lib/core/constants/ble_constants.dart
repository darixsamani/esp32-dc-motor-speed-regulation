/// Constantes qui DOIVENT correspondre au code Arduino (Config.h).
class BleConstants {
  BleConstants._();

  static const String deviceName = 'ESP32-DC-Motor';
  static const String serviceUuid = '4fafc201-1fb5-459e-8fcc-c5c9c331914b';
  static const String commandCharUuid = 'beb5483e-36e1-4688-b7f5-ea07361b26a8';
  static const String statusCharUuid = 'beb5483e-36e1-4688-b7f5-ea07361b26a9';

  /// Doit etre egal a Config::MAX_RPM cote Arduino.
  static const double maxRpm = 100.0;

  static const Duration scanTimeout = Duration(seconds: 8);
  static const Duration connectTimeout = Duration(seconds: 15);
}

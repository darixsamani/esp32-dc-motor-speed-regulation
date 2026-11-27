import 'dart:typed_data';

import '../models/motor_status.dart';

/// Protocole BLE : miroir exact de BleInterface.h cote Arduino.
class MotorProtocol {
  MotorProtocol._();

  // ---- Commandes (texte ASCII) ----
  static const String start = 'START';
  static const String stop = 'STOP';

  static String mode(ControlMode m) =>
      m == ControlMode.open ? 'MODE:OPEN' : 'MODE:CLOSED';

  static String setpoint(double rpm) => 'SP:${rpm.toStringAsFixed(1)}';
  static String kp(double v) => 'KP:${v.toStringAsFixed(3)}';
  static String ki(double v) => 'KI:${v.toStringAsFixed(3)}';
  static String kd(double v) => 'KD:${v.toStringAsFixed(3)}';

  // ---- Etat (8 octets, little-endian) ----
  // [0..1] consigne x10 | [2..3] mesure x10 | [4..5] PWM % x10 | [6] marche | [7] mode
  static MotorStatus? decodeStatus(List<int> data) {
    if (data.length < 8) return null;
    final b = ByteData.sublistView(Uint8List.fromList(data));
    return MotorStatus(
      setpointRpm: b.getInt16(0, Endian.little) / 10.0,
      measuredRpm: b.getInt16(2, Endian.little) / 10.0,
      dutyPercent: b.getInt16(4, Endian.little) / 10.0,
      running: data[6] == 1,
      mode: data[7] == 1 ? ControlMode.closed : ControlMode.open,
    );
  }
}

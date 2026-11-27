import 'package:esp32_motor_control/data/ble/motor_protocol.dart';
import 'package:esp32_motor_control/data/models/motor_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('decodeStatus lit correctement la trame de 8 octets', () {
    // consigne 100.0 | mesure 50.0 | pwm 45.0 | marche | boucle fermee
    final s = MotorProtocol.decodeStatus(
        [0xE8, 0x03, 0xF4, 0x01, 0xC2, 0x01, 1, 1]);
    expect(s, isNotNull);
    expect(s!.setpointRpm, 100.0);
    expect(s.measuredRpm, 50.0);
    expect(s.dutyPercent, 45.0);
    expect(s.running, true);
    expect(s.mode, ControlMode.closed);
    expect(s.errorRpm, 50.0);
  });

  test('decodeStatus gere les valeurs negatives et le mode ouvert', () {
    final s = MotorProtocol.decodeStatus(
        [0x00, 0x00, 0xF6, 0xFF, 0x00, 0x00, 0, 0]);
    expect(s!.measuredRpm, -1.0);
    expect(s.running, false);
    expect(s.mode, ControlMode.open);
  });

  test('decodeStatus rejette une trame trop courte', () {
    expect(MotorProtocol.decodeStatus([1, 2, 3]), isNull);
  });

  test('commandes texte', () {
    expect(MotorProtocol.setpoint(75), 'SP:75.0');
    expect(MotorProtocol.mode(ControlMode.open), 'MODE:OPEN');
    expect(MotorProtocol.mode(ControlMode.closed), 'MODE:CLOSED');
    expect(MotorProtocol.kp(0.2), 'KP:0.200');
  });
}

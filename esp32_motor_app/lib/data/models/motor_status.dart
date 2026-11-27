enum ControlMode { open, closed }

extension ControlModeX on ControlMode {
  String get label =>
      this == ControlMode.open ? 'Boucle ouverte' : 'Boucle fermée';
}

/// Etat recu de l'ESP32 (notification BLE, 8 octets).
class MotorStatus {
  const MotorStatus({
    required this.setpointRpm,
    required this.measuredRpm,
    required this.dutyPercent,
    required this.running,
    required this.mode,
  });

  final double setpointRpm;
  final double measuredRpm;
  final double dutyPercent;
  final bool running;
  final ControlMode mode;

  /// Erreur de vitesse = consigne - mesure
  double get errorRpm => setpointRpm - measuredRpm;
}

/// Un point de l'historique pour les courbes.
class TelemetryPoint {
  const TelemetryPoint({
    required this.t,
    required this.setpoint,
    required this.measured,
    required this.duty,
  });

  final double t; // secondes depuis le debut de la session
  final double setpoint;
  final double measured;
  final double duty;

  double get error => setpoint - measured;
}

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/ble_constants.dart';
import '../data/ble/ble_service.dart';
import '../data/ble/motor_protocol.dart';
import '../data/models/motor_status.dart';
import 'ble_providers.dart';

class MotorState {
  const MotorState({
    this.status,
    this.targetRpm = 0,
    this.history = const <TelemetryPoint>[],
    this.paused = false,
    this.error,
    this.errorId = 0,
  });

  /// Dernier etat recu de l'ESP32
  final MotorStatus? status;

  /// Consigne choisie dans l'interface (curseur)
  final double targetRpm;

  /// Historique pour les courbes
  final List<TelemetryPoint> history;
  final bool paused;
  final String? error;
  final int errorId;

  MotorState copyWith({
    MotorStatus? status,
    double? targetRpm,
    List<TelemetryPoint>? history,
    bool? paused,
    String? error,
    int? errorId,
  }) {
    return MotorState(
      status: status ?? this.status,
      targetRpm: targetRpm ?? this.targetRpm,
      history: history ?? this.history,
      paused: paused ?? this.paused,
      error: error ?? this.error,
      errorId: errorId ?? this.errorId,
    );
  }
}

class MotorNotifier extends Notifier<MotorState> {
  static const int maxPoints = 300; // 60 s a 5 Hz
  static const Duration _liveSendInterval = Duration(milliseconds: 200);

  DateTime _t0 = DateTime.now();
  DateTime _lastLiveSend = DateTime.fromMillisecondsSinceEpoch(0);
  bool _synced = false;

  BleService get _ble => ref.read(bleServiceProvider);

  @override
  MotorState build() {
    final ble = ref.watch(bleServiceProvider);
    final statusSub = ble.statusStream.listen(_onStatus);
    final linkSub = ble.linkStream.listen((link) {
      if (!link.isConnected) _synced = false;
    });
    ref.onDispose(() {
      statusSub.cancel();
      linkSub.cancel();
    });
    return const MotorState();
  }

  void _onStatus(MotorStatus s) {
    final now = DateTime.now();

    // A la premiere trame apres connexion, on aligne le curseur sur l'ESP32
    var target = state.targetRpm;
    if (!_synced) {
      target = s.setpointRpm;
      _synced = true;
    }

    var history = state.history;
    if (!state.paused) {
      final t = now.difference(_t0).inMilliseconds / 1000.0;
      final next = <TelemetryPoint>[
        ...history,
        TelemetryPoint(
          t: t,
          setpoint: s.setpointRpm,
          measured: s.measuredRpm,
          duty: s.dutyPercent,
        ),
      ];
      history =
          next.length > maxPoints ? next.sublist(next.length - maxPoints) : next;
    }

    state = state.copyWith(status: s, targetRpm: target, history: history);
  }

  // ---------------- Consigne ----------------
  /// Mise a jour locale + envoi limite pendant le glissement du curseur
  void setTarget(double rpm) {
    final v = rpm.clamp(0.0, BleConstants.maxRpm).toDouble();
    state = state.copyWith(targetRpm: v);

    final now = DateTime.now();
    if (_ble.link.isConnected &&
        now.difference(_lastLiveSend) >= _liveSendInterval) {
      _lastLiveSend = now;
      unawaited(_run(() => _ble.sendCommand(MotorProtocol.setpoint(v))));
    }
  }

  Future<void> sendTarget() =>
      _run(() => _ble.sendCommand(MotorProtocol.setpoint(state.targetRpm)));

  Future<void> setTargetAndSend(double rpm) {
    state = state.copyWith(
        targetRpm: rpm.clamp(0.0, BleConstants.maxRpm).toDouble());
    return sendTarget();
  }

  // ---------------- Commandes ----------------
  Future<void> start() => _run(() async {
        await _ble.sendCommand(MotorProtocol.setpoint(state.targetRpm));
        await _ble.sendCommand(MotorProtocol.start);
      });

  Future<void> stop() => _run(() => _ble.sendCommand(MotorProtocol.stop));

  Future<void> setMode(ControlMode mode) =>
      _run(() => _ble.sendCommand(MotorProtocol.mode(mode)));

  Future<void> setGains(double kp, double ki, double kd) => _run(() async {
        await _ble.sendCommand(MotorProtocol.kp(kp));
        await _ble.sendCommand(MotorProtocol.ki(ki));
        await _ble.sendCommand(MotorProtocol.kd(kd));
      });

  // ---------------- Historique ----------------
  void togglePause() => state = state.copyWith(paused: !state.paused);

  void clearHistory() {
    _t0 = DateTime.now();
    state = state.copyWith(history: const <TelemetryPoint>[]);
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      state = state.copyWith(error: e.toString(), errorId: state.errorId + 1);
    }
  }
}

final motorProvider =
    NotifierProvider<MotorNotifier, MotorState>(MotorNotifier.new);

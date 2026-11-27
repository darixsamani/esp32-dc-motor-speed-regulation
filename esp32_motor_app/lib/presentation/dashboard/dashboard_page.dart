import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/ble_constants.dart';
import '../../data/ble/ble_service.dart';
import '../../data/models/motor_status.dart';
import '../../providers/ble_providers.dart';
import '../../providers/motor_controller.dart';
import '../widgets/connection_banner.dart';
import 'widgets/control_mode_selector.dart';
import 'widgets/motor_buttons.dart';
import 'widgets/pid_tuning_card.dart';
import 'widgets/setpoint_control.dart';
import 'widgets/speed_gauge.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Affiche les erreurs d'envoi de commande
    ref.listen<int>(motorProvider.select((s) => s.errorId), (prev, next) {
      final msg = ref.read(motorProvider).error;
      if (msg == null) return;
      final messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(SnackBar(
        content: Text(msg),
        backgroundColor: Theme.of(context).colorScheme.error,
      ));
    });

    final link =
        ref.watch(linkInfoProvider).valueOrNull ?? BleLinkInfo.disconnected;
    final motor = ref.watch(motorProvider);
    final notifier = ref.read(motorProvider.notifier);
    final connected = link.isConnected;
    final status = motor.status;
    final mode = status?.mode ?? ControlMode.closed;
    final running = status?.running ?? false;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const ConnectionBanner(),
        const SizedBox(height: 8),
        Center(
          child: SpeedGauge(
            measured: status?.measuredRpm ?? 0,
            setpoint: status?.setpointRpm ?? motor.targetRpm,
            maxRpm: BleConstants.maxRpm,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            Chip(
              avatar: Icon(running ? Icons.play_arrow : Icons.stop, size: 18),
              label: Text(running ? 'En marche' : 'Arrêté'),
            ),
            Chip(
              avatar: Icon(
                mode == ControlMode.closed ? Icons.sync : Icons.arrow_right_alt,
                size: 18,
              ),
              label: Text(mode.label),
            ),
            Chip(
              avatar: const Icon(Icons.bolt, size: 18),
              label:
                  Text('PWM ${(status?.dutyPercent ?? 0).toStringAsFixed(1)} %'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ControlModeSelector(
          mode: mode,
          enabled: connected,
          onChanged: notifier.setMode,
        ),
        const SizedBox(height: 12),
        SetpointControl(
          target: motor.targetRpm,
          maxRpm: BleConstants.maxRpm,
          enabled: connected,
          openLoop: mode == ControlMode.open,
          onChanged: notifier.setTarget,
          onChangeEnd: notifier.sendTarget,
          onQuickSet: notifier.setTargetAndSend,
        ),
        const SizedBox(height: 12),
        MotorButtons(
          running: running,
          enabled: connected,
          onStart: notifier.start,
          onStop: notifier.stop,
        ),
        const SizedBox(height: 12),
        PidTuningCard(
          enabled: connected && mode == ControlMode.closed,
          onApply: notifier.setGains,
        ),
      ],
    );
  }
}

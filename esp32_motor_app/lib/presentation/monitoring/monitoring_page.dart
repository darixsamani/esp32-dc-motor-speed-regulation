import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/ble_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/motor_status.dart';
import '../../providers/motor_controller.dart';
import '../widgets/connection_banner.dart';
import 'widgets/stat_tile.dart';
import 'widgets/telemetry_chart.dart';

class MonitoringPage extends ConsumerWidget {
  const MonitoringPage({super.key});

  static const double _window = 60; // secondes affichees

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final motor = ref.watch(motorProvider);
    final notifier = ref.read(motorProvider.notifier);
    final status = motor.status;
    final history = motor.history;

    final children = <Widget>[
      const ConnectionBanner(),
      const SizedBox(height: 8),
      GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        childAspectRatio: 2.1,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        children: [
          StatTile(
            label: 'RPM mesurée',
            value: (status?.measuredRpm ?? 0).toStringAsFixed(1),
            unit: 'tr/min',
            color: AppTheme.measuredColor,
            icon: Icons.speed,
          ),
          StatTile(
            label: 'Consigne',
            value: (status?.setpointRpm ?? 0).toStringAsFixed(1),
            unit: 'tr/min',
            color: AppTheme.setpointColor,
            icon: Icons.flag,
          ),
          StatTile(
            label: 'PWM',
            value: (status?.dutyPercent ?? 0).toStringAsFixed(1),
            unit: '%',
            color: AppTheme.dutyColor,
            icon: Icons.bolt,
          ),
          StatTile(
            label: 'Erreur',
            value: (status?.errorRpm ?? 0).toStringAsFixed(1),
            unit: 'tr/min',
            color: AppTheme.errorColor,
            icon: Icons.error_outline,
          ),
        ],
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          Expanded(
            child: Text(
              status == null
                  ? 'Aucune donnée reçue'
                  : '${status.mode.label}  •  ${status.running ? 'En marche' : 'Arrêté'}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          OutlinedButton.icon(
            onPressed: notifier.togglePause,
            icon: Icon(motor.paused ? Icons.play_arrow : Icons.pause),
            label: Text(motor.paused ? 'Reprendre' : 'Pause'),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: notifier.clearHistory,
            icon: const Icon(Icons.delete_outline),
            label: const Text('Effacer'),
          ),
        ],
      ),
      const SizedBox(height: 8),
    ];

    if (history.isEmpty) {
      children.add(const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(
          child: Text(
            "En attente de données…\nConnectez-vous à l'ESP32 pour voir les courbes.",
            textAlign: TextAlign.center,
          ),
        ),
      ));
    } else {
      final lastT = history.last.t;
      final maxX = lastT < _window ? _window : lastT;
      final minX = maxX - _window;

      List<FlSpot> spots(double Function(TelemetryPoint p) f) =>
          history.map((p) => FlSpot(p.t, f(p))).toList();

      final maxSpeed = history.fold<double>(BleConstants.maxRpm,
          (m, p) => math.max(m, math.max(p.measured, p.setpoint)));
      final maxAbsErr =
          history.fold<double>(5.0, (m, p) => math.max(m, p.error.abs()));

      children.addAll([
        TelemetryChart(
          title: 'Vitesse (tr/min)',
          series: [
            ChartSeries(
                label: 'Consigne',
                color: AppTheme.setpointColor,
                spots: spots((p) => p.setpoint)),
            ChartSeries(
                label: 'Mesure',
                color: AppTheme.measuredColor,
                spots: spots((p) => p.measured)),
          ],
          minX: minX,
          maxX: maxX,
          minY: 0,
          maxY: maxSpeed * 1.1,
        ),
        const SizedBox(height: 8),
        TelemetryChart(
          title: 'PWM (%)',
          series: [
            ChartSeries(
                label: 'PWM',
                color: AppTheme.dutyColor,
                spots: spots((p) => p.duty)),
          ],
          minX: minX,
          maxX: maxX,
          minY: 0,
          maxY: 100,
        ),
        const SizedBox(height: 8),
        TelemetryChart(
          title: 'Erreur (tr/min)',
          series: [
            ChartSeries(
                label: 'Consigne - mesure',
                color: AppTheme.errorColor,
                spots: spots((p) => p.error)),
          ],
          minX: minX,
          maxX: maxX,
          minY: -maxAbsErr * 1.2,
          maxY: maxAbsErr * 1.2,
        ),
      ]);
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: children,
    );
  }
}

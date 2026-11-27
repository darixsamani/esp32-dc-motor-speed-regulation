import 'package:flutter/material.dart';

/// Jauge circulaire : vitesse mesuree au centre, consigne dessous.
class SpeedGauge extends StatelessWidget {
  const SpeedGauge({
    super.key,
    required this.measured,
    required this.setpoint,
    required this.maxRpm,
  });

  final double measured;
  final double setpoint;
  final double maxRpm;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final ratio = (measured / maxRpm).clamp(0.0, 1.0).toDouble();

    return SizedBox(
      width: 220,
      height: 220,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: ratio,
              strokeWidth: 14,
              color: scheme.primary,
              backgroundColor: scheme.outlineVariant,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                measured.toStringAsFixed(1),
                style: textTheme.displayMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const Text('tr/min (mesure)'),
              const SizedBox(height: 8),
              Text(
                'Consigne : ${setpoint.toStringAsFixed(1)}',
                style: textTheme.titleMedium?.copyWith(color: scheme.tertiary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

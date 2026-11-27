import 'package:flutter/material.dart';

class SetpointControl extends StatelessWidget {
  const SetpointControl({
    super.key,
    required this.target,
    required this.maxRpm,
    required this.enabled,
    required this.openLoop,
    required this.onChanged,
    required this.onChangeEnd,
    required this.onQuickSet,
  });

  final double target;
  final double maxRpm;
  final bool enabled;
  final bool openLoop;
  final void Function(double rpm) onChanged;
  final VoidCallback onChangeEnd;
  final void Function(double rpm) onQuickSet;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final presets = <double>[0, 0.25, 0.5, 0.75, 1.0];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child:
                      Text('Vitesse souhaitée', style: textTheme.titleMedium),
                ),
                Text('${target.toStringAsFixed(1)} tr/min',
                    style: textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold)),
              ],
            ),
            Row(
              children: [
                IconButton(
                  onPressed: enabled ? () => onQuickSet(target - 1) : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Expanded(
                  child: Slider(
                    value: target.clamp(0.0, maxRpm).toDouble(),
                    min: 0,
                    max: maxRpm,
                    divisions: (maxRpm * 2).round(),
                    label: target.toStringAsFixed(1),
                    onChanged: enabled ? onChanged : null,
                    onChangeEnd: enabled ? (_) => onChangeEnd() : null,
                  ),
                ),
                IconButton(
                  onPressed: enabled ? () => onQuickSet(target + 1) : null,
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
            Wrap(
              spacing: 8,
              children: [
                for (final p in presets)
                  ActionChip(
                    label: Text('${(p * 100).round()} %'),
                    onPressed: enabled ? () => onQuickSet(p * maxRpm) : null,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              openLoop
                  ? 'Boucle ouverte : PWM = consigne / vitesse max. La vitesse réelle peut dériver avec la charge.'
                  : 'Boucle fermée : le PID ajuste le PWM pour atteindre la consigne.',
              style: textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

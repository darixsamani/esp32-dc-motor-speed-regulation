import 'package:flutter/material.dart';

import '../../../data/models/motor_status.dart';

class ControlModeSelector extends StatelessWidget {
  const ControlModeSelector({
    super.key,
    required this.mode,
    required this.enabled,
    required this.onChanged,
  });

  final ControlMode mode;
  final bool enabled;
  final void Function(ControlMode mode) onChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Mode de commande',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<ControlMode>(
                segments: const [
                  ButtonSegment<ControlMode>(
                    value: ControlMode.open,
                    label: Text('Ouverte'),
                    icon: Icon(Icons.arrow_right_alt),
                  ),
                  ButtonSegment<ControlMode>(
                    value: ControlMode.closed,
                    label: Text('Fermée (PID)'),
                    icon: Icon(Icons.sync),
                  ),
                ],
                selected: <ControlMode>{mode},
                onSelectionChanged:
                    enabled ? (set) => onChanged(set.first) : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

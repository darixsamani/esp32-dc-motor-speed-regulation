import 'package:flutter/material.dart';

class MotorButtons extends StatelessWidget {
  const MotorButtons({
    super.key,
    required this.running,
    required this.enabled,
    required this.onStart,
    required this.onStop,
  });

  final bool running;
  final bool enabled;
  final VoidCallback onStart;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Expanded(
          child: FilledButton.icon(
            onPressed: enabled && !running ? onStart : null,
            style: FilledButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(56),
            ),
            icon: const Icon(Icons.play_arrow),
            label: const Text('DÉMARRER'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton.icon(
            onPressed: enabled && running ? onStop : null,
            style: FilledButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
              minimumSize: const Size.fromHeight(56),
            ),
            icon: const Icon(Icons.stop),
            label: const Text('ARRÊT'),
          ),
        ),
      ],
    );
  }
}

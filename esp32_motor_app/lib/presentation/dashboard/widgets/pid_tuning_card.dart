import 'package:flutter/material.dart';

/// Reglage des gains Kp / Ki / Kd (boucle fermee uniquement).
/// Valeurs initiales = valeurs par defaut du code Arduino (Config.h).
class PidTuningCard extends StatefulWidget {
  const PidTuningCard({super.key, required this.enabled, required this.onApply});

  final bool enabled;
  final void Function(double kp, double ki, double kd) onApply;

  @override
  State<PidTuningCard> createState() => _PidTuningCardState();
}

class _PidTuningCardState extends State<PidTuningCard> {
  final TextEditingController _kp = TextEditingController(text: '0.20');
  final TextEditingController _ki = TextEditingController(text: '0.60');
  final TextEditingController _kd = TextEditingController(text: '0.00');

  @override
  void dispose() {
    _kp.dispose();
    _ki.dispose();
    _kd.dispose();
    super.dispose();
  }

  double? _parse(TextEditingController c) {
    final v = double.tryParse(c.text.trim().replaceAll(',', '.'));
    if (v == null || v < 0) return null;
    return v;
  }

  void _apply() {
    final kp = _parse(_kp);
    final ki = _parse(_ki);
    final kd = _parse(_kd);
    if (kp == null || ki == null || kd == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Valeurs invalides (nombres positifs attendus).'),
      ));
      return;
    }
    widget.onApply(kp, ki, kd);
  }

  Widget _field(String label, TextEditingController c) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: TextField(
          controller: c,
          enabled: widget.enabled,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ExpansionTile(
        leading: const Icon(Icons.tune),
        title: const Text('Réglage du PID'),
        subtitle: Text(widget.enabled
            ? "Gains envoyés à l'ESP32"
            : 'Disponible en boucle fermée et connecté'),
        childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
        children: [
          Row(
            children: [
              _field('Kp', _kp),
              _field('Ki', _ki),
              _field('Kd', _kd),
            ],
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: widget.enabled ? _apply : null,
              icon: const Icon(Icons.send),
              label: const Text('Appliquer'),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            "Les gains actuels de l'ESP32 ne sont pas relus : les champs affichent les valeurs par défaut du code Arduino.",
            style: TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }
}

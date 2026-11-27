import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/ble/ble_service.dart';
import '../../providers/ble_providers.dart';

class BleStatusChip extends ConsumerWidget {
  const BleStatusChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final link =
        ref.watch(linkInfoProvider).valueOrNull ?? BleLinkInfo.disconnected;

    IconData icon;
    String label;
    switch (link.state) {
      case BleLinkState.connected:
        icon = Icons.bluetooth_connected;
        label = 'Connecté';
        break;
      case BleLinkState.connecting:
        icon = Icons.bluetooth_searching;
        label = 'Connexion…';
        break;
      case BleLinkState.disconnected:
        icon = Icons.bluetooth_disabled;
        label = 'Hors ligne';
        break;
    }

    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Chip(
        avatar: Icon(icon, size: 18),
        label: Text(label),
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/ble/ble_service.dart';
import '../../providers/ble_providers.dart';
import '../../providers/tab_provider.dart';

/// Bandeau affiche quand le smartphone n'est pas connecte a l'ESP32.
class ConnectionBanner extends ConsumerWidget {
  const ConnectionBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final link =
        ref.watch(linkInfoProvider).valueOrNull ?? BleLinkInfo.disconnected;
    if (link.isConnected) return const SizedBox.shrink();

    final connecting = link.state == BleLinkState.connecting;
    final scheme = Theme.of(context).colorScheme;

    return Card(
      color: scheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.bluetooth_disabled, color: scheme.onSecondaryContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    connecting ? 'Connexion en cours…' : 'Non connecté',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: scheme.onSecondaryContainer,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "L'ESP32 continue d'exécuter sa dernière consigne, même sans smartphone.",
                    style: TextStyle(color: scheme.onSecondaryContainer),
                  ),
                ],
              ),
            ),
            if (!connecting)
              TextButton(
                onPressed: () => ref.read(tabIndexProvider.notifier).select(0),
                child: const Text('Connecter'),
              ),
          ],
        ),
      ),
    );
  }
}

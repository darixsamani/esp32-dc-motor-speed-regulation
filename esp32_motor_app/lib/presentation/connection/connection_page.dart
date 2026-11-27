import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/ble_constants.dart';
import '../../data/ble/ble_service.dart';
import '../../providers/ble_providers.dart';
import '../../providers/connection_controller.dart';

class ConnectionPage extends ConsumerWidget {
  const ConnectionPage({super.key});

  static String _adapterLabel(BluetoothAdapterState s) {
    switch (s) {
      case BluetoothAdapterState.on:
        return 'Bluetooth activé';
      case BluetoothAdapterState.off:
        return 'Bluetooth désactivé';
      case BluetoothAdapterState.turningOn:
        return 'Activation du Bluetooth…';
      case BluetoothAdapterState.turningOff:
        return 'Désactivation du Bluetooth…';
      case BluetoothAdapterState.unauthorized:
        return 'Bluetooth non autorisé';
      case BluetoothAdapterState.unavailable:
        return 'Bluetooth indisponible';
      default:
        return 'État Bluetooth inconnu';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<ConnectionUiState>(connectionControllerProvider, (prev, next) {
      final msg = next.message;
      if (msg == null) return;
      final messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(SnackBar(
        content: Text(msg),
        backgroundColor:
            next.isError ? Theme.of(context).colorScheme.error : null,
      ));
    });

    final controller = ref.read(connectionControllerProvider.notifier);
    final adapter = ref.watch(adapterStateProvider).valueOrNull ??
        BluetoothAdapterState.unknown;
    final link =
        ref.watch(linkInfoProvider).valueOrNull ?? BleLinkInfo.disconnected;
    final scanning = ref.watch(isScanningProvider).valueOrNull ?? false;
    final results =
        ref.watch(scanResultsProvider).valueOrNull ?? const <ScanResult>[];

    final visible = results
        .where((r) => r.isMotorController || r.displayName.isNotEmpty)
        .toList()
      ..sort((a, b) {
        if (a.isMotorController != b.isMotorController) {
          return a.isMotorController ? -1 : 1;
        }
        return b.rssi.compareTo(a.rssi);
      });

    final busy = link.state == BleLinkState.connecting;
    final adapterOn = adapter == BluetoothAdapterState.on;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // ---- Etat Bluetooth du telephone ----
        Card(
          child: ListTile(
            leading:
                Icon(adapterOn ? Icons.bluetooth : Icons.bluetooth_disabled),
            title: Text(_adapterLabel(adapter)),
            subtitle: const Text('État du Bluetooth du smartphone'),
            trailing: adapterOn
                ? null
                : TextButton(
                    onPressed: controller.turnOnBluetooth,
                    child: const Text('Activer'),
                  ),
          ),
        ),
        const SizedBox(height: 8),

        // ---- Etat de la liaison avec l'ESP32 ----
        _LinkCard(link: link, onDisconnect: controller.disconnect),
        const SizedBox(height: 16),

        // ---- Recherche ----
        Row(
          children: [
            Expanded(
              child: Text('Appareils à proximité',
                  style: Theme.of(context).textTheme.titleMedium),
            ),
            if (scanning)
              const Padding(
                padding: EdgeInsets.only(right: 12),
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            FilledButton.icon(
              onPressed: busy
                  ? null
                  : (scanning ? controller.stopScan : controller.startScan),
              icon: Icon(scanning ? Icons.stop : Icons.search),
              label: Text(scanning ? 'Arrêter' : 'Rechercher'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (visible.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Column(
              children: [
                const Icon(Icons.bluetooth_searching, size: 48),
                const SizedBox(height: 8),
                Text(
                  scanning
                      ? 'Recherche en cours…'
                      : 'Appuyez sur « Rechercher » pour trouver ${BleConstants.deviceName}.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          )
        else
          for (final r in visible)
            Card(
              child: ListTile(
                leading: Icon(
                  Icons.memory,
                  color: r.isMotorController
                      ? Theme.of(context).colorScheme.primary
                      : null,
                ),
                title: Text(
                    r.displayName.isEmpty ? 'Appareil inconnu' : r.displayName),
                subtitle: Text('${r.device.remoteId.str}  •  ${r.rssi} dBm'
                    '${r.isMotorController ? '\nESP32 moteur détecté' : ''}'),
                isThreeLine: r.isMotorController,
                trailing: FilledButton.tonal(
                  onPressed: busy || link.isConnected
                      ? null
                      : () => controller.connect(r),
                  child: const Text('Connecter'),
                ),
              ),
            ),
      ],
    );
  }
}

class _LinkCard extends StatelessWidget {
  const _LinkCard({required this.link, required this.onDisconnect});

  final BleLinkInfo link;
  final VoidCallback onDisconnect;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    IconData icon;
    String title;
    Color? color;

    switch (link.state) {
      case BleLinkState.connected:
        icon = Icons.link;
        title = 'Connecté';
        color = scheme.primaryContainer;
        break;
      case BleLinkState.connecting:
        icon = Icons.sync;
        title = 'Connexion en cours…';
        color = scheme.tertiaryContainer;
        break;
      case BleLinkState.disconnected:
        icon = Icons.link_off;
        title = 'Non connecté';
        color = null;
        break;
    }

    final name = link.deviceName;
    final shownName = (name == null || name.isEmpty) ? 'Appareil' : name;
    final id = link.deviceId;

    return Card(
      color: color,
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(
          link.state == BleLinkState.disconnected
              ? "Aucune liaison avec l'ESP32"
              : (id == null ? shownName : '$shownName\n$id'),
        ),
        isThreeLine: link.state != BleLinkState.disconnected && link.deviceId != null,
        trailing: link.isConnected
            ? OutlinedButton(
                onPressed: onDisconnect,
                child: const Text('Déconnecter'),
              )
            : null,
      ),
    );
  }
}

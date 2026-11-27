import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/services/permission_service.dart';
import '../data/ble/ble_service.dart';
import 'ble_providers.dart';
import 'tab_provider.dart';

/// Message ponctuel a afficher dans l'interface (SnackBar).
class ConnectionUiState {
  const ConnectionUiState({this.message, this.isError = false});

  final String? message;
  final bool isError;
}

class ConnectionController extends Notifier<ConnectionUiState> {
  @override
  ConnectionUiState build() => const ConnectionUiState();

  BleService get _ble => ref.read(bleServiceProvider);

  void _notify(String message, {bool error = false}) {
    state = ConnectionUiState(message: message, isError: error);
  }

  Future<void> startScan() async {
    final perm = await PermissionService.ensureBlePermissions();
    if (perm == BlePermissionResult.permanentlyDenied) {
      _notify(
          'Permission Bluetooth refusée définitivement : activez-la dans les paramètres.',
          error: true);
      await PermissionService.openSettings();
      return;
    }
    if (perm == BlePermissionResult.denied) {
      _notify("Permission Bluetooth requise pour rechercher l'ESP32.",
          error: true);
      return;
    }

    final adapter = ref.read(adapterStateProvider).valueOrNull;
    if (adapter != BluetoothAdapterState.on) {
      _notify('Activez le Bluetooth du téléphone.', error: true);
      return;
    }

    try {
      await _ble.startScan();
    } catch (e) {
      _notify('Échec de la recherche : $e', error: true);
    }
  }

  Future<void> stopScan() async {
    try {
      await _ble.stopScan();
    } catch (_) {}
  }

  Future<void> turnOnBluetooth() async {
    try {
      await _ble.turnOnBluetooth();
    } catch (e) {
      _notify("Impossible d'activer le Bluetooth automatiquement : $e",
          error: true);
    }
  }

  Future<void> connect(ScanResult result) async {
    final name = result.displayName;
    try {
      await _ble.connect(result.device, name: name);
      _notify(name.isEmpty ? 'Connecté' : 'Connecté à $name');
      ref.read(tabIndexProvider.notifier).select(1); // -> Dashboard
    } catch (e) {
      _notify('Connexion impossible : $e', error: true);
    }
  }

  Future<void> disconnect() => _ble.disconnect();
}

final connectionControllerProvider =
    NotifierProvider<ConnectionController, ConnectionUiState>(
        ConnectionController.new);

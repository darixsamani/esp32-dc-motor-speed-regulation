import 'dart:async';
import 'dart:convert';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../../core/constants/ble_constants.dart';
import '../models/motor_status.dart';
import 'motor_protocol.dart';

class BleException implements Exception {
  const BleException(this.message);
  final String message;

  @override
  String toString() => message;
}

enum BleLinkState { disconnected, connecting, connected }

class BleLinkInfo {
  const BleLinkInfo(this.state, {this.deviceName, this.deviceId});

  final BleLinkState state;
  final String? deviceName;
  final String? deviceId;

  static const BleLinkInfo disconnected = BleLinkInfo(BleLinkState.disconnected);

  bool get isConnected => state == BleLinkState.connected;
}

extension ScanResultX on ScanResult {
  String get displayName {
    final adv = advertisementData.advName;
    if (adv.isNotEmpty) return adv;
    return device.platformName;
  }

  bool get isMotorController =>
      displayName == BleConstants.deviceName ||
      advertisementData.serviceUuids.contains(Guid(BleConstants.serviceUuid));
}

/// Encapsule flutter_blue_plus : scan, connexion, envoi de commandes, reception de l'etat.
class BleService {
  BluetoothDevice? _device;
  BluetoothCharacteristic? _commandChar;
  StreamSubscription<BluetoothConnectionState>? _connSub;
  StreamSubscription<List<int>>? _statusSub;

  final StreamController<BleLinkInfo> _linkController =
      StreamController<BleLinkInfo>.broadcast();
  final StreamController<MotorStatus> _statusController =
      StreamController<MotorStatus>.broadcast();

  BleLinkInfo _link = BleLinkInfo.disconnected;
  bool _disposed = false;

  BleLinkInfo get link => _link;

  Stream<BleLinkInfo> get linkStream async* {
    yield _link;
    yield* _linkController.stream;
  }

  Stream<MotorStatus> get statusStream => _statusController.stream;
  Stream<BluetoothAdapterState> get adapterStateStream =>
      FlutterBluePlus.adapterState;
  Stream<List<ScanResult>> get scanResultsStream => FlutterBluePlus.scanResults;
  Stream<bool> get isScanningStream => FlutterBluePlus.isScanning;

  // ---------------- Scan ----------------
  Future<void> startScan() =>
      FlutterBluePlus.startScan(timeout: BleConstants.scanTimeout);

  Future<void> stopScan() => FlutterBluePlus.stopScan();

  Future<void> turnOnBluetooth() => FlutterBluePlus.turnOn();

  // ---------------- Connexion ----------------
  Future<void> connect(BluetoothDevice device, {String? name}) async {
    if (_link.state != BleLinkState.disconnected) {
      await disconnect();
    }
    final label = (name != null && name.isNotEmpty) ? name : device.platformName;
    _setLink(BleLinkInfo(BleLinkState.connecting,
        deviceName: label, deviceId: device.remoteId.str));

    try {
      await FlutterBluePlus.stopScan();
      await device.connect(timeout: BleConstants.connectTimeout);
      _device = device;

      _connSub = device.connectionState.listen((state) {
        if (state == BluetoothConnectionState.disconnected) {
          _handleDisconnected();
        }
      });

      final services = await device.discoverServices();
      final serviceGuid = Guid(BleConstants.serviceUuid);
      BluetoothService? service;
      for (final s in services) {
        if (s.uuid == serviceGuid) {
          service = s;
          break;
        }
      }
      if (service == null) {
        throw const BleException(
            "Service moteur introuvable : ce n'est pas l'ESP32 du projet ?");
      }

      final cmdGuid = Guid(BleConstants.commandCharUuid);
      final statusGuid = Guid(BleConstants.statusCharUuid);
      BluetoothCharacteristic? cmd;
      BluetoothCharacteristic? status;
      for (final c in service.characteristics) {
        if (c.uuid == cmdGuid) cmd = c;
        if (c.uuid == statusGuid) status = c;
      }
      if (cmd == null || status == null) {
        throw const BleException("Caractéristiques BLE manquantes sur l'ESP32.");
      }

      _commandChar = cmd;
      _statusSub = status.onValueReceived.listen(_onStatusData);
      await status.setNotifyValue(true);

      // Lecture initiale pour synchroniser l'interface immediatement
      try {
        _onStatusData(await status.read());
      } catch (_) {}

      _setLink(BleLinkInfo(BleLinkState.connected,
          deviceName: label, deviceId: device.remoteId.str));
    } catch (e) {
      try {
        await device.disconnect();
      } catch (_) {}
      _cleanup();
      _setLink(BleLinkInfo.disconnected);
      rethrow;
    }
  }

  Future<void> disconnect() async {
    final d = _device;
    _cleanup();
    _setLink(BleLinkInfo.disconnected);
    if (d != null) {
      try {
        await d.disconnect();
      } catch (_) {}
    }
  }

  // ---------------- Commandes ----------------
  Future<void> sendCommand(String command) async {
    final c = _commandChar;
    if (c == null || !_link.isConnected) {
      throw const BleException("Non connecté à l'ESP32.");
    }
    await c.write(utf8.encode(command), withoutResponse: false);
  }

  // ---------------- Interne ----------------
  void _onStatusData(List<int> data) {
    final s = MotorProtocol.decodeStatus(data);
    if (s != null && !_disposed) _statusController.add(s);
  }

  void _handleDisconnected() {
    if (_link.state == BleLinkState.disconnected) return;
    _cleanup();
    _setLink(BleLinkInfo.disconnected);
  }

  void _cleanup() {
    _connSub?.cancel();
    _statusSub?.cancel();
    _connSub = null;
    _statusSub = null;
    _commandChar = null;
    _device = null;
  }

  void _setLink(BleLinkInfo info) {
    _link = info;
    if (!_disposed) _linkController.add(info);
  }

  void dispose() {
    _disposed = true;
    _cleanup();
    _linkController.close();
    _statusController.close();
  }
}

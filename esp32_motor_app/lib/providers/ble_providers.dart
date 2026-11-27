import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/ble/ble_service.dart';

final bleServiceProvider = Provider<BleService>((ref) {
  final service = BleService();
  ref.onDispose(service.dispose);
  return service;
});

final adapterStateProvider = StreamProvider<BluetoothAdapterState>(
    (ref) => ref.watch(bleServiceProvider).adapterStateStream);

final scanResultsProvider = StreamProvider<List<ScanResult>>(
    (ref) => ref.watch(bleServiceProvider).scanResultsStream);

final isScanningProvider = StreamProvider<bool>(
    (ref) => ref.watch(bleServiceProvider).isScanningStream);

final linkInfoProvider = StreamProvider<BleLinkInfo>(
    (ref) => ref.watch(bleServiceProvider).linkStream);

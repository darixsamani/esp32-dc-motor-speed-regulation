import 'dart:io' show Platform;

import 'package:permission_handler/permission_handler.dart';

enum BlePermissionResult { granted, denied, permanentlyDenied }

class PermissionService {
  PermissionService._();

  /// Demande les permissions necessaires au scan / a la connexion BLE.
  static Future<BlePermissionResult> ensureBlePermissions() async {
    if (Platform.isIOS) {
      final status = await Permission.bluetooth.request();
      if (status.isGranted) return BlePermissionResult.granted;
      return status.isPermanentlyDenied
          ? BlePermissionResult.permanentlyDenied
          : BlePermissionResult.denied;
    }

    if (!Platform.isAndroid) return BlePermissionResult.granted;

    final result = await <Permission>[
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.locationWhenInUse, // utile surtout pour Android <= 11
    ].request();

    final scan = result[Permission.bluetoothScan];
    final connect = result[Permission.bluetoothConnect];
    final location = result[Permission.locationWhenInUse];

    final btOk = (scan?.isGranted ?? false) && (connect?.isGranted ?? false);
    final locOk = location?.isGranted ?? false;
    if (btOk || locOk) return BlePermissionResult.granted;

    final permanent = (scan?.isPermanentlyDenied ?? false) ||
        (connect?.isPermanentlyDenied ?? false);
    return permanent
        ? BlePermissionResult.permanentlyDenied
        : BlePermissionResult.denied;
  }

  static Future<bool> openSettings() => openAppSettings();
}

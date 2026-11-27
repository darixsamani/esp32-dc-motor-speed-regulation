import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/motor_controller.dart';
import '../providers/tab_provider.dart';
import 'connection/connection_page.dart';
import 'dashboard/dashboard_page.dart';
import 'monitoring/monitoring_page.dart';
import 'widgets/ble_status_chip.dart';

/// Une seule page : trois sections accessibles par le menu du bas.
class HomeShell extends ConsumerWidget {
  const HomeShell({super.key});

  static const List<String> _titles = ['Connexion', 'Dashboard', 'Monitoring'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Demarre l'ecoute des notifications BLE des l'ouverture de l'application
    ref.read(motorProvider);

    final index = ref.watch(tabIndexProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[index]),
        actions: const [BleStatusChip()],
      ),
      body: IndexedStack(
        index: index,
        children: const [
          ConnectionPage(),
          DashboardPage(),
          MonitoringPage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) =>
            ref.read(tabIndexProvider.notifier).select(i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.bluetooth_outlined),
            selectedIcon: Icon(Icons.bluetooth),
            label: 'Connexion',
          ),
          NavigationDestination(
            icon: Icon(Icons.speed_outlined),
            selectedIcon: Icon(Icons.speed),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.show_chart_outlined),
            selectedIcon: Icon(Icons.show_chart),
            label: 'Monitoring',
          ),
        ],
      ),
    );
  }
}

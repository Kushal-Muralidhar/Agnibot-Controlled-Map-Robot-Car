import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app_state.dart';
import 'theme/app_theme.dart';
import 'tabs/dashboard_tab.dart';
import 'tabs/controls_tab.dart';
import 'tabs/scan_tab.dart';
import 'tabs/results_tab.dart';
import 'tabs/mapping_tab.dart';
import 'tabs/activity_log_tab.dart';
import 'tabs/device_info_tab.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(),
      child: const AgniBotApp(),
    ),
  );
}

class AgniBotApp extends StatelessWidget {
  const AgniBotApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Agnibot Control',
      theme: AppTheme.darkTheme,
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int index = 0;

  final pages = const [
    DashboardTab(),
    ControlsTab(),
    ScanTab(),
    ResultsTab(),
    MappingTab(),
    ActivityLogTab(),
    DeviceInfoTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.gamepad), label: 'Controls'),
          NavigationDestination(icon: Icon(Icons.radar), label: 'Scan'),
          NavigationDestination(icon: Icon(Icons.list), label: 'Results'),
          NavigationDestination(icon: Icon(Icons.map), label: 'Map'),
          NavigationDestination(icon: Icon(Icons.terminal), label: 'Log'),
          NavigationDestination(icon: Icon(Icons.info), label: 'Device'),
        ],
      ),
    );
  }
}

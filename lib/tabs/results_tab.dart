import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';
import '../theme/app_theme.dart';

class ResultsTab extends StatefulWidget {
  const ResultsTab({super.key});

  @override
  State<ResultsTab> createState() => _ResultsTabState();
}

class _ResultsTabState extends State<ResultsTab> {
  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text("RESULTS"),
            backgroundColor: AppTheme.cardDark,
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () => appState.getScanData(),
                tooltip: "Refresh",
              ),
            ],
          ),
          body: Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Scan Results",
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                if (appState.scanData != null)
                  Expanded(
                    child: ListView.builder(
                      itemCount: appState.scanData!['results']?.length ?? 0,
                      itemBuilder: (context, index) {
                        final network = appState.scanData!['results'][index];
                        return Card(
                          color: AppTheme.cardDark,
                          child: ListTile(
                            title: Text(
                              network['ssid'] ?? 'Unknown Network',
                              style: const TextStyle(color: AppTheme.textPrimary),
                            ),
                            subtitle: Text(
                              'RSSI: ${network['rssi']} dBm | Channel: ${network['channel']}',
                              style: const TextStyle(color: AppTheme.textSecondary),
                            ),
                            leading: Icon(
                              Icons.wifi,
                              color: AppTheme.accentCyan,
                            ),
                          ),
                        );
                      },
                    ),
                  )
                else
                  const Expanded(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.wifi_off,
                            size: 64,
                            color: AppTheme.textSecondary,
                          ),
                          SizedBox(height: 16),
                          Text(
                            "No scan data available",
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 18,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            "Run a scan to see results",
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

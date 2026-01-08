import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';

class StatusTab extends StatelessWidget {
  const StatusTab({super.key});

  Widget statusRow(String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.cyanAccent.withOpacity(0.4),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.cyanAccent,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(title: const Text("System Status")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            statusRow(
              "Drive ESP32",
              state.driveConnected ? "CONNECTED" : "DISCONNECTED",
            ),
            statusRow(
              "Scan ESP32",
              state.scanConnected ? "CONNECTED" : "DISCONNECTED",
            ),
            statusRow("Current Mode", state.currentMode),
            statusRow("Scan State", state.scanState),
            statusRow("Last Command", state.lastCommand),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';

class MovementTab extends StatelessWidget {
  const MovementTab({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    Widget controlButton(String label, IconData icon, String command) {
      return ElevatedButton(
        onPressed: () => state.sendCommand(command),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon),
            const SizedBox(width: 6),
            Text(label),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Movement Control")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            controlButton("FORWARD", Icons.arrow_upward, "MOVE_FORWARD"),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                controlButton("LEFT", Icons.arrow_back, "MOVE_LEFT"),
                const SizedBox(width: 12),
                controlButton("STOP", Icons.stop_circle, "STOP"),
                const SizedBox(width: 12),
                controlButton("RIGHT", Icons.arrow_forward, "MOVE_RIGHT"),
              ],
            ),
            const SizedBox(height: 14),
            controlButton("BACKWARD", Icons.arrow_downward, "MOVE_BACKWARD"),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: state.driveConnected ? null : state.connectDrive,
              child: Text(
                state.driveConnected
                    ? "Drive ESP32 Connected"
                    : "Connect Drive ESP32",
              ),
            ),
          ],
        ),
      ),
    );
  }
}

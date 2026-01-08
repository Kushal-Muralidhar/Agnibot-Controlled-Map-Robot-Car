import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';
import '../theme/app_theme.dart';

class ScanTab extends StatefulWidget {
  const ScanTab({super.key});

  @override
  State<ScanTab> createState() => _ScanTabState();
}

class _ScanTabState extends State<ScanTab> {
  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(title: const Text("COMMAND CONTROL")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Status Display
            Container(
              padding: const EdgeInsets.all(24),
              decoration: AppTheme.glassmorphism(),
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: state.scanState == "RUNNING"
                        ? AppTheme.accentCyan.withOpacity(0.2)
                        : AppTheme.textSecondary.withOpacity(0.1),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: state.scanState == "RUNNING"
                          ? AppTheme.accentCyan.withOpacity(0.5)
                          : AppTheme.textSecondary.withOpacity(0.3),
                        width: 2,
                      ),
                      boxShadow: state.scanState == "RUNNING"
                        ? AppTheme.neonGlow(AppTheme.accentCyan, blur: 20)
                        : null,
                    ),
                    child: Icon(
                      state.scanState == "RUNNING" ? Icons.radar : Icons.radar_outlined,
                      color: state.scanState == "RUNNING" ? AppTheme.accentCyan : AppTheme.textSecondary,
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    state.scanState,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: state.scanState == "RUNNING" ? AppTheme.accentCyan : AppTheme.textPrimary,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    state.scanState == "RUNNING" ? "Scan in progress..." : "Ready for commands",
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            // Command Buttons
            _buildCommandButton(
              context,
              "START Wi-Fi SCAN",
              Icons.wifi,
              AppTheme.accentCyan,
              state.scanState == "RUNNING",
              () async {
                await state.sendCommand("SCAN_WIFI");
                Future.delayed(const Duration(seconds: 5), () {
                  state.refreshScanData();
                });
              },
            ),
            const SizedBox(height: 12),
            _buildCommandButton(
              context,
              "START BLE SCAN",
              Icons.bluetooth,
              AppTheme.accentBlue,
              state.scanState == "RUNNING",
              () async {
                await state.sendCommand("SCAN_BLE");
                Future.delayed(const Duration(seconds: 5), () {
                  state.refreshScanData();
                });
              },
            ),
            const SizedBox(height: 12),
            _buildCommandButton(
              context,
              "STOP SCAN",
              Icons.stop_circle,
              AppTheme.errorRed,
              state.scanState != "RUNNING",
              () => state.sendCommand("STOP_SCAN"),
            ),
            const SizedBox(height: 24),
            
            // Connection Status
            Container(
              padding: const EdgeInsets.all(16),
              decoration: AppTheme.glassmorphism(
                color: state.scanConnected ? AppTheme.accentGreen : AppTheme.errorRed,
                opacity: 0.1,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: state.scanConnected ? AppTheme.accentGreen : AppTheme.errorRed,
                      shape: BoxShape.circle,
                      boxShadow: AppTheme.neonGlow(
                        state.scanConnected ? AppTheme.accentGreen : AppTheme.errorRed,
                        blur: 8,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    state.scanConnected ? "DEVICE CONNECTED" : "DEVICE DISCONNECTED",
                    style: TextStyle(
                      color: state.scanConnected ? AppTheme.accentGreen : AppTheme.errorRed,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCommandButton(
    BuildContext context,
    String label,
    IconData icon,
    Color color,
    bool isDisabled,
    VoidCallback onPressed,
  ) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDisabled
          ? AppTheme.cardDark.withOpacity(0.3)
          : color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDisabled
            ? AppTheme.textSecondary.withOpacity(0.2)
            : color.withOpacity(0.5),
          width: 1.5,
        ),
        boxShadow: isDisabled ? null : AppTheme.neonGlow(color, blur: 10),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isDisabled ? null : onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: isDisabled ? AppTheme.textSecondary : color, size: 24),
                const SizedBox(width: 12),
                Text(
                  label,
                  style: TextStyle(
                    color: isDisabled ? AppTheme.textSecondary : color,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

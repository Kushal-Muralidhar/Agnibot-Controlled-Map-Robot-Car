import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';
import '../theme/app_theme.dart';

class ControlsTab extends StatelessWidget {
  const ControlsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("MOVEMENT CONTROL"),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: state.driveConnected
                ? AppTheme.accentGreen.withOpacity(0.15)
                : AppTheme.errorRed.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: state.driveConnected
                  ? AppTheme.accentGreen.withOpacity(0.5)
                  : AppTheme.errorRed.withOpacity(0.5),
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: state.driveConnected
                      ? AppTheme.accentGreen
                      : AppTheme.errorRed,
                    shape: BoxShape.circle,
                    boxShadow: AppTheme.neonGlow(
                      state.driveConnected
                        ? AppTheme.accentGreen
                        : AppTheme.errorRed,
                      blur: 4,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  state.driveConnected ? "CONNECTED" : "DISCONNECTED",
                  style: TextStyle(
                    color: state.driveConnected
                      ? AppTheme.accentGreen
                      : AppTheme.errorRed,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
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
                  Icon(
                    state.driveConnected ? Icons.directions_car : Icons.directions_car_outlined,
                    size: 64,
                    color: state.driveConnected
                      ? AppTheme.accentCyan
                      : AppTheme.textSecondary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    state.driveConnected ? "DRIVE SYSTEM ACTIVE" : "DRIVE SYSTEM OFFLINE",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: state.driveConnected
                        ? AppTheme.accentCyan
                        : AppTheme.textSecondary,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    state.currentMode == "MOVING" ? "MOVING" : "IDLE",
                    style: TextStyle(
                      fontSize: 14,
                      color: state.currentMode == "MOVING" 
                        ? AppTheme.accentCyan 
                        : AppTheme.textSecondary,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Movement Controls Grid
            _buildControlButton(
              context,
              "FORWARD",
              Icons.arrow_upward,
              AppTheme.accentCyan,
              state.driveConnected,
              () => state.sendCommand("FORWARD"),
            ),
            const SizedBox(height: 16),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildControlButton(
                  context,
                  "LEFT",
                  Icons.arrow_back,
                  AppTheme.accentBlue,
                  state.driveConnected,
                  () => state.sendCommand("LEFT"),
                  isCompact: true,
                ),
                const SizedBox(width: 16),
                _buildControlButton(
                  context,
                  "STOP",
                  Icons.stop_circle,
                  AppTheme.errorRed,
                  state.driveConnected,
                  () => state.sendCommand("STOP"),
                  isCompact: true,
                ),
                const SizedBox(width: 16),
                _buildControlButton(
                  context,
                  "RIGHT",
                  Icons.arrow_forward,
                  AppTheme.accentBlue,
                  state.driveConnected,
                  () => state.sendCommand("RIGHT"),
                  isCompact: true,
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            _buildControlButton(
              context,
              "BACKWARD",
              Icons.arrow_downward,
              AppTheme.accentCyan,
              state.driveConnected,
              () => state.sendCommand("BACKWARD"),
            ),
            const SizedBox(height: 32),

            // Connection Button
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: state.driveConnected
                  ? AppTheme.accentGreen.withOpacity(0.1)
                  : AppTheme.accentCyan.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: state.driveConnected
                    ? AppTheme.accentGreen.withOpacity(0.5)
                    : AppTheme.accentCyan.withOpacity(0.5),
                  width: 1.5,
                ),
                boxShadow: state.driveConnected
                  ? AppTheme.neonGlow(AppTheme.accentGreen, blur: 10)
                  : AppTheme.neonGlow(AppTheme.accentCyan, blur: 10),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: state.driveConnected ? null : state.connectDrive,
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 24),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          state.driveConnected
                            ? Icons.check_circle
                            : Icons.power_settings_new,
                          color: state.driveConnected
                            ? AppTheme.accentGreen
                            : AppTheme.accentCyan,
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          state.driveConnected
                            ? "DRIVE ESP32 CONNECTED"
                            : "CONNECT DRIVE ESP32",
                          style: TextStyle(
                            color: state.driveConnected
                              ? AppTheme.accentGreen
                              : AppTheme.accentCyan,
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
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton(
    BuildContext context,
    String label,
    IconData icon,
    Color color,
    bool isEnabled,
    VoidCallback onPressed, {
    bool isCompact = false,
  }) {
    return Container(
      width: isCompact ? 100 : double.infinity,
      height: isCompact ? 100 : 70,
      decoration: BoxDecoration(
        color: isEnabled
          ? color.withOpacity(0.1)
          : AppTheme.cardDark.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isEnabled
            ? color.withOpacity(0.5)
            : AppTheme.textSecondary.withOpacity(0.2),
          width: 1.5,
        ),
        boxShadow: isEnabled ? AppTheme.neonGlow(color, blur: 10) : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isEnabled ? onPressed : null,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  color: isEnabled ? color : AppTheme.textSecondary,
                  size: isCompact ? 32 : 28,
                ),
                if (!isCompact) ...[
                  const SizedBox(height: 8),
                  Text(
                    label,
                    style: TextStyle(
                      color: isEnabled ? color : AppTheme.textSecondary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}


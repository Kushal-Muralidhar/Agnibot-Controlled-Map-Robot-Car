import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../app_state.dart';

class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("DASHBOARD"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<AppState>().refreshStatus();
            },
            tooltip: "Refresh",
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Device Status Card
            _buildStatusCard(context),
            const SizedBox(height: 16),
            
            // Device Information
            _buildSectionTitle("DEVICE INFORMATION"),
            const SizedBox(height: 12),
            _buildInfoCard(context),
            const SizedBox(height: 16),
            
            // System Metrics
            _buildSectionTitle("SYSTEM METRICS"),
            const SizedBox(height: 12),
            _buildMetricsGrid(context),
            const SizedBox(height: 16),
            
            // Quick Actions
            _buildSectionTitle("QUICK ACTIONS"),
            const SizedBox(height: 12),
            _buildQuickActions(context),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard(BuildContext context) {
    final appState = context.watch<AppState>();
    final anyOnline = appState.scanConnected || appState.driveConnected;
    final lastUpdate = appState.serverReachable ? "Active now" : "Server offline";

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.glassmorphism(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "DEVICE STATUS",
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppTheme.textSecondary,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                ),
              ),
              _buildStatusIndicator(anyOnline),
            ],
          ),
          const SizedBox(height: 20),
          
          // Scan ESP32 Status
          _buildDeviceStatusRow(
            context,
            "SCAN ESP32",
            appState.scanConnected,
            "SCAN-ESP32-001",
            "172.20.10.2",
            AppTheme.accentCyan,
          ),
          const SizedBox(height: 16),
          
          // Drive ESP32 Status
          _buildDeviceStatusRow(
            context,
            "DRIVE ESP32",
            appState.driveConnected,
            "DRIVE-ESP32-002",
            "172.20.10.3",
            AppTheme.accentGreen,
          ),
          
          const SizedBox(height: 20),
          Row(
            children: [
              _buildStatusBadge("STATE", appState.currentMode, AppTheme.accentBlue),
              const SizedBox(width: 12),
              _buildStatusBadge("UPDATED", lastUpdate, 
                appState.serverReachable ? AppTheme.textSecondary : AppTheme.errorRed),
            ],
          ),
          
          if (appState.errorMessage != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.errorRed.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppTheme.errorRed.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.error_outline,
                    color: AppTheme.errorRed,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      appState.errorMessage!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.errorRed,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDeviceStatusRow(BuildContext context, String deviceType, bool isConnected, 
      String deviceName, String deviceIP, Color accentColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isConnected ? accentColor.withOpacity(0.05) : AppTheme.cardDark.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isConnected ? accentColor.withOpacity(0.2) : AppTheme.textSecondary.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Device Icon
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isConnected ? accentColor.withOpacity(0.2) : AppTheme.textSecondary.withOpacity(0.1),
              shape: BoxShape.circle,
              border: Border.all(
                color: isConnected ? accentColor.withOpacity(0.5) : AppTheme.textSecondary.withOpacity(0.3),
                width: 2,
              ),
              boxShadow: isConnected ? AppTheme.neonGlow(accentColor, blur: 10) : null,
            ),
            child: Icon(
              Icons.memory,
              color: isConnected ? accentColor : AppTheme.textSecondary,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          
          // Device Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      deviceType,
                      style: TextStyle(
                        color: isConnected ? accentColor : AppTheme.textSecondary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildConnectionBadge(isConnected, accentColor),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  isConnected ? deviceName : "Disconnected",
                  style: TextStyle(
                    color: isConnected ? AppTheme.textPrimary : AppTheme.textSecondary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isConnected ? deviceIP : "N/A",
                  style: TextStyle(
                    color: isConnected ? AppTheme.textSecondary : AppTheme.textSecondary.withOpacity(0.6),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          
          // Status Icon
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: isConnected ? accentColor : AppTheme.textSecondary.withOpacity(0.4),
              shape: BoxShape.circle,
              boxShadow: isConnected ? AppTheme.neonGlow(accentColor, blur: 6) : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectionBadge(bool isConnected, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: isConnected ? color.withOpacity(0.15) : AppTheme.errorRed.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isConnected ? color.withOpacity(0.5) : AppTheme.errorRed.withOpacity(0.5),
          width: 1,
        ),
      ),
      child: Text(
        isConnected ? "ON" : "OFF",
        style: TextStyle(
          color: isConnected ? color : AppTheme.errorRed,
          fontSize: 9,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildStatusIndicator(bool isOnline) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isOnline 
          ? AppTheme.successGreen.withOpacity(0.15)
          : AppTheme.errorRed.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isOnline 
            ? AppTheme.successGreen.withOpacity(0.5)
            : AppTheme.errorRed.withOpacity(0.5),
          width: 1.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: isOnline ? AppTheme.successGreen : AppTheme.errorRed,
              shape: BoxShape.circle,
              boxShadow: AppTheme.neonGlow(
                isOnline ? AppTheme.successGreen : AppTheme.errorRed,
                blur: 8,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            isOnline ? "ONLINE" : "OFFLINE",
            style: TextStyle(
              color: isOnline ? AppTheme.successGreen : AppTheme.errorRed,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 10,
              fontWeight: FontWeight.w500,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context) {
    final appState = context.watch<AppState>();
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.glassmorphism(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "DEVICE INFORMATION",
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 16),
          
          // Scan ESP32 Info
          _buildDeviceInfoSection(
            context,
            "SCAN ESP32",
            appState.scanConnected,
            "SCAN-ESP32-001",
            "172.20.10.2",
            "AA:BB:CC:DD:EE:FF",
            "v2.4.1",
            "2d 14h 32m",
            AppTheme.accentCyan,
          ),
          const SizedBox(height: 16),
          
          // Drive ESP32 Info
          _buildDeviceInfoSection(
            context,
            "DRIVE ESP32",
            appState.driveConnected,
            "DRIVE-ESP32-002",
            "172.20.10.3",
            "BB:CC:DD:EE:FF:AA",
            "v2.4.1",
            "1d 8h 15m",
            AppTheme.accentGreen,
          ),
        ],
      ),
    );
  }

  Widget _buildDeviceInfoSection(BuildContext context, String deviceType, bool isConnected,
      String deviceName, String deviceIP, String macAddress, String firmware, String uptime, Color accentColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isConnected ? accentColor.withOpacity(0.05) : AppTheme.cardDark.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isConnected ? accentColor.withOpacity(0.2) : AppTheme.textSecondary.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                deviceType,
                style: TextStyle(
                  color: isConnected ? accentColor : AppTheme.textSecondary,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(width: 8),
              _buildConnectionBadge(isConnected, accentColor),
            ],
          ),
          const SizedBox(height: 12),
          _buildInfoRow(context, "Device Name", isConnected ? deviceName : "N/A", accentColor),
          const Divider(color: AppTheme.textSecondary, height: 16),
          _buildInfoRow(context, "IP Address", isConnected ? deviceIP : "N/A", accentColor),
          const Divider(color: AppTheme.textSecondary, height: 16),
          _buildInfoRow(context, "MAC Address", isConnected ? macAddress : "N/A", accentColor),
          const Divider(color: AppTheme.textSecondary, height: 16),
          _buildInfoRow(context, "Firmware", isConnected ? firmware : "N/A", accentColor),
          const Divider(color: AppTheme.textSecondary, height: 16),
          _buildInfoRow(context, "Uptime", isConnected ? uptime : "N/A", accentColor),
        ],
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value, Color accentColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: value == "N/A" ? AppTheme.textSecondary : accentColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildMetricsGrid(BuildContext context) {
    final appState = context.watch<AppState>();
    
    return Row(
      children: [
        // Scan ESP32 Metrics
        Expanded(
          child: _buildMetricCard(
            context,
            "SCAN ESP32",
            appState.scanConnected,
            "Scans",
            appState.scanConnected ? "127" : "-",
            "Devices",
            appState.scanConnected ? "23" : "-",
            AppTheme.accentCyan,
          ),
        ),
        const SizedBox(width: 16),
        
        // Drive ESP32 Metrics
        Expanded(
          child: _buildMetricCard(
            context,
            "DRIVE ESP32",
            appState.driveConnected,
            "Battery",
            appState.driveConnected ? "85%" : "-",
            "Temp",
            appState.driveConnected ? "39°C" : "-",
            AppTheme.accentGreen,
          ),
        ),
      ],
    );
  }

  Widget _buildMetricCard(BuildContext context, String deviceType, bool isConnected,
      String metric1Label, String metric1Value, String metric2Label, String metric2Value, Color accentColor) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isConnected ? accentColor.withOpacity(0.05) : AppTheme.cardDark.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isConnected ? accentColor.withOpacity(0.2) : AppTheme.textSecondary.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                deviceType,
                style: TextStyle(
                  color: isConnected ? accentColor : AppTheme.textSecondary,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(width: 8),
              _buildConnectionBadge(isConnected, accentColor),
            ],
          ),
          const SizedBox(height: 16),
          
          // Metric 1
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                metric1Label,
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                metric1Value,
                style: TextStyle(
                  color: isConnected ? accentColor : AppTheme.textSecondary,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Metric 2
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                metric2Label,
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                metric2Value,
                style: TextStyle(
                  color: isConnected ? accentColor : AppTheme.textSecondary,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final appState = context.watch<AppState>();

    return Row(
      children: [
        Expanded(
          child: _buildActionButton(
            context,
            "Start Scan",
            Icons.radar,
            AppTheme.accentCyan,
            appState.scanConnected ? () => appState.sendCommand("SCAN") : null,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildActionButton(
            context,
            "Stop Scan",
            Icons.stop,
            AppTheme.errorRed,
            appState.scanConnected ? () => appState.sendCommand("STOP") : null,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildActionButton(
            context,
            "Connect Drive",
            Icons.settings_remote,
            AppTheme.accentGreen,
            !appState.driveConnected ? () => appState.connectDrive() : null,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    String label,
    IconData icon,
    Color color,
    VoidCallback? onPressed,
  ) {
    final isEnabled = onPressed != null;
    
    return Container(
      decoration: BoxDecoration(
        color: isEnabled ? color.withOpacity(0.1) : AppTheme.textSecondary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isEnabled ? color.withOpacity(0.5) : AppTheme.textSecondary.withOpacity(0.2), 
          width: 1.5,
        ),
        boxShadow: isEnabled ? AppTheme.neonGlow(color, blur: 10) : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: isEnabled ? color : AppTheme.textSecondary, size: 20),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    color: isEnabled ? color : AppTheme.textSecondary,
                    fontSize: 14,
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

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        color: AppTheme.textSecondary,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 2,
      ),
    );
  }
}


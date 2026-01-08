import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../app_state.dart';

class DeviceInfoTab extends StatelessWidget {
  const DeviceInfoTab({super.key});

  // Device information templates
  static Map<String, String> _getDeviceInfo(String deviceType, bool isConnected) {
    if (!isConnected) {
      return {
        "Device Name": "N/A",
        "Model": "N/A",
        "MAC Address": "N/A",
        "IP Address": "N/A",
        "Subnet Mask": "N/A",
        "Gateway": "N/A",
        "Firmware Version": "N/A",
        "Hardware Revision": "N/A",
        "Serial Number": "N/A",
        "Manufacturing Date": "N/A",
        "Uptime": "N/A",
        "Last Boot": "N/A",
        "Total Scans": "N/A",
        "Total Devices Detected": "N/A",
        "Memory Usage": "N/A",
        "CPU Temperature": "N/A",
        "WiFi Signal": "N/A",
        "Battery Level": "N/A",
      };
    }

    if (deviceType == "SCAN") {
      return {
        "Device Name": "SCAN-ESP32-001",
        "Model": "ESP32-WROOM-32",
        "MAC Address": "AA:BB:CC:DD:EE:FF",
        "IP Address": "172.20.10.2",
        "Subnet Mask": "255.255.255.0",
        "Gateway": "172.20.10.1",
        "Firmware Version": "v2.4.1",
        "Hardware Revision": "Rev 3.2",
        "Serial Number": "ESP32-2024-001234",
        "Manufacturing Date": "2024-08-15",
        "Uptime": "2 days, 14 hours, 32 minutes",
        "Last Boot": "2025-01-13 00:00:00",
        "Total Scans": "1,247",
        "Total Devices Detected": "3,891",
        "Memory Usage": "45%",
        "CPU Temperature": "42°C",
        "WiFi Signal": "-47 dBm",
        "Battery Level": "N/A (AC Powered)",
      };
    } else {
      return {
        "Device Name": "DRIVE-ESP32-002",
        "Model": "ESP32-WROOM-32",
        "MAC Address": "BB:CC:DD:EE:FF:AA",
        "IP Address": "172.20.10.3",
        "Subnet Mask": "255.255.255.0",
        "Gateway": "172.20.10.1",
        "Firmware Version": "v2.4.1",
        "Hardware Revision": "Rev 3.2",
        "Serial Number": "ESP32-2024-001235",
        "Manufacturing Date": "2024-08-16",
        "Uptime": "1 day, 8 hours, 15 minutes",
        "Last Boot": "2025-01-14 00:00:00",
        "Total Scans": "N/A",
        "Total Devices Detected": "N/A",
        "Memory Usage": "38%",
        "CPU Temperature": "39°C",
        "WiFi Signal": "-52 dBm",
        "Battery Level": "85%",
      };
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("DEVICE INFORMATION"),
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
      body: Consumer<AppState>(
        builder: (context, appState, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Scan ESP32 Device
                _buildDeviceCard(
                  context,
                  "SCAN ESP32",
                  appState.scanConnected,
                  _getDeviceInfo("SCAN", appState.scanConnected),
                  AppTheme.accentCyan,
                ),
                const SizedBox(height: 24),
                
                // Drive ESP32 Device
                _buildDeviceCard(
                  context,
                  "DRIVE ESP32",
                  appState.driveConnected,
                  _getDeviceInfo("DRIVE", appState.driveConnected),
                  AppTheme.accentGreen,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDeviceCard(BuildContext context, String deviceType, bool isConnected, 
      Map<String, String> deviceInfo, Color accentColor) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isConnected ? accentColor.withOpacity(0.3) : AppTheme.textSecondary.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // Device Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isConnected ? accentColor.withOpacity(0.1) : AppTheme.cardDark,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: isConnected ? accentColor.withOpacity(0.2) : AppTheme.textSecondary.withOpacity(0.1),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isConnected ? accentColor.withOpacity(0.5) : AppTheme.textSecondary.withOpacity(0.3),
                      width: 2,
                    ),
                    boxShadow: isConnected ? AppTheme.neonGlow(accentColor, blur: 15) : null,
                  ),
                  child: Icon(
                    Icons.memory,
                    color: isConnected ? accentColor : AppTheme.textSecondary,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            deviceInfo["Device Name"]!,
                            style: TextStyle(
                              color: isConnected ? accentColor : AppTheme.textSecondary,
                              fontSize: 20,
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
                        deviceInfo["Model"]!,
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // Device Information Sections
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _buildInfoSection("SYSTEM INFORMATION", [
                  "MAC Address",
                  "Serial Number",
                  "Manufacturing Date",
                ], deviceInfo, accentColor),
                const SizedBox(height: 16),
                
                _buildInfoSection("NETWORK INFORMATION", [
                  "IP Address",
                  "Subnet Mask",
                  "Gateway",
                  "WiFi Signal",
                ], deviceInfo, accentColor),
                const SizedBox(height: 16),
                
                _buildInfoSection("FIRMWARE INFORMATION", [
                  "Firmware Version",
                  "Hardware Revision",
                ], deviceInfo, accentColor),
                const SizedBox(height: 16),
                
                if (deviceType == "SCAN") ...[
                  _buildInfoSection("STATISTICS", [
                    "Uptime",
                    "Last Boot",
                    "Total Scans",
                    "Total Devices Detected",
                  ], deviceInfo, accentColor),
                ] else ...[
                  _buildInfoSection("STATISTICS", [
                    "Uptime",
                    "Last Boot",
                    "Battery Level",
                  ], deviceInfo, accentColor),
                ],
                const SizedBox(height: 16),
                
                _buildInfoSection("SYSTEM STATUS", [
                  "Memory Usage",
                  "CPU Temperature",
                ], deviceInfo, accentColor),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectionBadge(bool isConnected, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isConnected ? color.withOpacity(0.15) : AppTheme.errorRed.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isConnected ? color.withOpacity(0.5) : AppTheme.errorRed.withOpacity(0.5),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: isConnected ? color : AppTheme.errorRed,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            isConnected ? "ONLINE" : "OFFLINE",
            style: TextStyle(
              color: isConnected ? color : AppTheme.errorRed,
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection(String title, List<String> keys, Map<String, String> deviceInfo, Color accentColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            title,
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 2,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.cardDark.withOpacity(0.5),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: accentColor.withOpacity(0.1),
              width: 1,
            ),
          ),
          child: Column(
            children: List.generate(keys.length, (index) {
              final key = keys[index];
              final isLast = index == keys.length - 1;
              return Column(
                children: [
                  _buildInfoRow(key, deviceInfo[key] ?? "N/A", accentColor),
                  if (!isLast)
                    Divider(
                      color: AppTheme.textSecondary.withOpacity(0.1),
                      height: 1,
                    ),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value, Color accentColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: value == "N/A" ? AppTheme.textSecondary : accentColor,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}


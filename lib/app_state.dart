import 'dart:async';
import 'package:flutter/material.dart';
import 'api_service.dart';

class AppState extends ChangeNotifier {
  bool driveConnected = false;
  bool scanConnected = false;
  bool serverReachable = true;

  String currentMode = "IDLE";
  String scanState = "IDLE";
  String lastCommand = "NONE";
  String? errorMessage;
  Map<String, dynamic>? scanData;
  Map<String, dynamic>? driveData;

  Timer? _pollTimer;
  
  // Movement history for both ESP32 devices
  List<Map<String, dynamic>> scanHistory = [];
  List<Map<String, dynamic>> driveHistory = [];
  
  // Current positions of both devices
  Map<String, double>? scanPosition;
  Map<String, double>? drivePosition;

  AppState() {
    startPolling();
    refreshActivityLogs(); // Initial load of activity logs
  }

  void startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      refreshStatus();
    });
  }

  Future<void> refreshStatus() async {
    try {
      final data = await ApiService.getStatus();
      
      // If we get here, server is reachable
      serverReachable = true;
      errorMessage = null;

      driveConnected = data["drive_connected"];
      scanConnected = data["scan_connected"];
      currentMode = data["current_mode"];
      scanState = data["scan_state"];
      lastCommand = data["last_command"];

      notifyListeners();
    } catch (e) {
      // Server down or unreachable
      serverReachable = false;
      errorMessage = "Cannot connect to backend server";
      
      // Reset all connection states
      driveConnected = false;
      scanConnected = false;
      currentMode = "IDLE";
      scanState = "IDLE";
      lastCommand = "NONE";
      
      notifyListeners();
    }
  }

  Future<void> sendCommand(String cmd) async {
    try {
      await ApiService.sendCommand(cmd);
      await refreshStatus();
    } catch (e) {
      errorMessage = "Failed to send command: $e";
      notifyListeners();
    }
  }

  Future<void> connectDrive() async {
    try {
      await ApiService.connectDrive();
      await refreshStatus();
    } catch (e) {
      errorMessage = "Failed to connect drive: $e";
      notifyListeners();
    }
  }

  Future<void> connectScan() async {
    try {
      await ApiService.connectScan();
      await refreshStatus();
    } catch (e) {
      errorMessage = "Failed to connect scan: $e";
      notifyListeners();
    }
  }

  Future<void> refreshScanData() async {
    try {
      final data = await ApiService.getMappedScanData();
      
      // Check if backend returned a message (no scan data available)
      if (data.containsKey('message')) {
        scanData = null;
      } else {
        scanData = data;
      }
      notifyListeners();
    } catch (_) {
      // No scan data available
      scanData = null;
      notifyListeners();
    }
  }

  Future<void> getScanData() async {
    await refreshScanData();
  }

  Future<void> refreshActivityLogs() async {
    try {
      activityLogs = await ApiService.getActivityLogs();
      notifyListeners();
    } catch (_) {
      // No logs available
      activityLogs = [];
      notifyListeners();
    }
  }

  List<Map<String, dynamic>> activityLogs = [];

  void _updateDevicePositions() {
    if (scanData != null) {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      
      // Update scan ESP32 position (center of scan area)
      scanPosition = {"x": 0.0, "y": 0.0};
      scanHistory.add({
        "x": 0.0,
        "y": 0.0,
        "timestamp": timestamp,
        "devices": scanData!["results"]?.length ?? 0,
      });
      
      // Update drive ESP32 position (simulated movement based on scan results)
      if (scanData!["results"] != null && scanData!["results"].isNotEmpty) {
        // Calculate center of detected devices as drive position
        final devices = scanData!["results"] as List;
        double centerX = 0, centerY = 0;
        
        for (final device in devices) {
          centerX += (device["x"] ?? 0.0) as double;
          centerY += (device["y"] ?? 0.0) as double;
        }
        
        centerX /= devices.length;
        centerY /= devices.length;
        
        drivePosition = {"x": centerX, "y": centerY};
        driveHistory.add({
          "x": centerX,
          "y": centerY,
          "timestamp": timestamp,
          "devices": devices.length,
        });
      }
      
      // Keep history limited to last 50 positions
      if (scanHistory.length > 50) scanHistory.removeAt(0);
      if (driveHistory.length > 50) driveHistory.removeAt(0);
    }
  }

  void clearMovementHistory() {
    scanHistory.clear();
    driveHistory.clear();
    scanPosition = null;
    drivePosition = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }
}

import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Use localhost for Chrome on same laptop
  // For phone/tablet access, change to: "http://172.20.10.2:8000"
  static const String baseUrl = "http://127.0.0.1:8000";

  static Future<void> sendCommand(String command) async {
    try {
      // Determine if it's a scan command or car command
      String endpoint = "/command";
      if (command == "FORWARD" || command == "BACKWARD" || 
          command == "LEFT" || command == "RIGHT" || command == "STOP") {
        endpoint = "/car/command";
      }
      
      final response = await http.post(
        Uri.parse("$baseUrl$endpoint"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"command": command}),
      );
      
      if (response.statusCode != 200) {
        throw Exception('Command failed: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to send command: $e');
    }
  }

  static Future<Map<String, dynamic>> getStatus() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/status"));
      
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Status request failed: ${response.statusCode}');
      }
    } catch (e) {
      // Return default disconnected status when server is unreachable
      return {
        "drive_connected": false,
        "scan_connected": false,
        "current_mode": "IDLE",
        "scan_state": "IDLE",
        "last_command": "NONE",
      };
    }
  }

  static Future<void> connectDrive() async {
    try {
      final response = await http.post(Uri.parse("$baseUrl/connect/drive"));
      if (response.statusCode != 200) {
        throw Exception('Drive connection failed: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to connect drive: $e');
    }
  }

  static Future<void> connectScan() async {
    try {
      final response = await http.post(Uri.parse("$baseUrl/connect/scan"));
      if (response.statusCode != 200) {
        throw Exception('Scan connection failed: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to connect scan: $e');
    }
  }

  static Future<Map<String, dynamic>> getMappedScanData() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/scan/data/mapped"));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Scan data request failed: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to get scan data: $e');
    }
  }

  static Future<List<Map<String, dynamic>>> getActivityLogs() async {
    try {
      final res = await http.get(Uri.parse("$baseUrl/logs"));
      final data = jsonDecode(res.body);
      return List<Map<String, dynamic>>.from(data['logs'] ?? []);
    } catch (e) {
      // Return empty list if backend doesn't have logs endpoint yet
      return [];
    }
  }
}

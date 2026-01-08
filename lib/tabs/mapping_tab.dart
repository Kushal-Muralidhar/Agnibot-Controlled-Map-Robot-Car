import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';
import '../theme/app_theme.dart';

class MappingTab extends StatefulWidget {
  const MappingTab({super.key});

  @override
  State<MappingTab> createState() => _MappingTabState();
}

class _MappingTabState extends State<MappingTab> {
  @override
  void initState() {
    super.initState();
    // Refresh scan data when tab is opened
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppState>().refreshScanData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("AREA MAPPING"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => state.refreshScanData(),
            tooltip: "Refresh",
          ),
          IconButton(
            icon: const Icon(Icons.fullscreen),
            onPressed: () {},
            tooltip: "Fullscreen",
          ),
        ],
      ),
      body: state.scanData == null || state.scanData!["results"] == null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: AppTheme.glassmorphism(),
                    child: Column(
                      children: [
                        Icon(
                          Icons.map_outlined,
                          size: 64,
                          color: AppTheme.textSecondary,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          state.scanData == null
                              ? "NO SCAN DATA"
                              : "NO DEVICES FOUND",
                          style: TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Run a scan to visualize device positions",
                          style: TextStyle(
                            color: AppTheme.textSecondary.withOpacity(0.7),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          : _buildMappingView(state.scanData!),
    );
  }

  Widget _buildMappingView(Map<String, dynamic> data) {
    final state = context.watch<AppState>();
    final results = data["results"] as List<dynamic>? ?? [];
    final scanType = data["type"] ?? "UNKNOWN";

    if (results.isEmpty) {
      return const Center(
        child: Text(
          "No devices to display",
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return Column(
      children: [
        // Info header
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.secondaryDark,
            border: Border(
              bottom: BorderSide(
                color: AppTheme.accentCyan.withOpacity(0.2),
                width: 1,
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.accentCyan.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: AppTheme.accentCyan.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      scanType,
                      style: const TextStyle(
                        color: AppTheme.accentCyan,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    "SCAN TYPE",
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Text(
                    "${results.length} DEVICES",
                    style: const TextStyle(
                      color: AppTheme.accentCyan,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(width: 16),
                  IconButton(
                    icon: const Icon(Icons.history_toggle_off, size: 18),
                    onPressed: () => state.clearMovementHistory(),
                    tooltip: "Clear History",
                    style: IconButton.styleFrom(
                      foregroundColor: AppTheme.errorRed,
                      backgroundColor: AppTheme.errorRed.withOpacity(0.1),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        // 2D Map
        Expanded(
          child: Center(
            child: CustomPaint(
              painter: MappingPainter(
                results,
                scanHistory: state.scanHistory,
                driveHistory: state.driveHistory,
                scanPosition: state.scanPosition,
                drivePosition: state.drivePosition,
              ),
              child: Container(),
            ),
          ),
        ),
        // Device list
        Container(
          height: 180,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.secondaryDark,
            border: Border(
              top: BorderSide(
                color: AppTheme.accentCyan.withOpacity(0.2),
                width: 1,
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: AppTheme.accentCyan,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    "Scan ESP32",
                    style: TextStyle(
                      color: AppTheme.accentCyan,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: AppTheme.accentGreen,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    "Drive ESP32",
                    style: TextStyle(
                      color: AppTheme.accentGreen,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.builder(
                  itemCount: results.length,
                  itemBuilder: (context, index) {
                    final device = results[index] as Map<String, dynamic>;
                    final name = device["ssid"] ?? device["name"] ?? "Unknown";
                    final rssi = device["rssi"] ?? "N/A";
                    final distance = device["distance"] ?? "N/A";
                    final x = device["x"] ?? 0.0;
                    final y = device["y"] ?? 0.0;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: AppTheme.glassmorphism(),
                      child: Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: AppTheme.warningOrange.withOpacity(0.2),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppTheme.warningOrange.withOpacity(0.5),
                                width: 1,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                "${index + 1}",
                                style: const TextStyle(
                                  color: AppTheme.warningOrange,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: const TextStyle(
                                    color: AppTheme.textPrimary,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "RSSI: $rssi dBm • ${distance}m • (${x.toStringAsFixed(1)}, ${y.toStringAsFixed(1)})",
                                  style: const TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class MappingPainter extends CustomPainter {
  final List<dynamic> devices;
  final List<Map<String, dynamic>> scanHistory;
  final List<Map<String, dynamic>> driveHistory;
  final Map<String, double>? scanPosition;
  final Map<String, double>? drivePosition;
  final double scale;

  MappingPainter(
    this.devices, {
    this.scanHistory = const [],
    this.driveHistory = const [],
    this.scanPosition,
    this.drivePosition,
    this.scale = 50.0,
  }) : super();

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height / 2;

    // Draw grid
    final gridPaint = Paint()
      ..color = AppTheme.textSecondary.withOpacity(0.15)
      ..strokeWidth = 1;

    // Vertical lines
    for (int i = -5; i <= 5; i++) {
      final x = centerX + (i * scale);
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        gridPaint,
      );
    }

    // Horizontal lines
    for (int i = -5; i <= 5; i++) {
      final y = centerY + (i * scale);
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        gridPaint,
      );
    }

    // Draw movement history paths
    _drawMovementPath(canvas, centerX, centerY, scanHistory, AppTheme.accentCyan);
    _drawMovementPath(canvas, centerX, centerY, driveHistory, AppTheme.accentGreen);

    // Draw connecting line between ESP32 devices with distance label
    if (scanPosition != null && drivePosition != null) {
      final scanX = centerX + (scanPosition!["x"]! * scale);
      final scanY = centerY - (scanPosition!["y"]! * scale);
      final driveX = centerX + (drivePosition!["x"]! * scale);
      final driveY = centerY - (drivePosition!["y"]! * scale);
      
      // Calculate distance between ESP32s
      final distance = _calculateDistance(
        scanPosition!["x"]!, scanPosition!["y"]!,
        drivePosition!["x"]!, drivePosition!["y"]!
      );
      
      // Draw connecting line
      final connectionPaint = Paint()
        ..color = AppTheme.accentBlue.withOpacity(0.6)
        ..strokeWidth = 2.0
        ..style = PaintingStyle.stroke;
      canvas.drawLine(
        Offset(scanX, scanY),
        Offset(driveX, driveY),
        connectionPaint,
      );
      
      // Draw distance label
      final midX = (scanX + driveX) / 2;
      final midY = (scanY + driveY) / 2;
      final distancePainter = TextPainter(
        text: TextSpan(
          text: "${distance.toStringAsFixed(1)}m",
          style: const TextStyle(
            color: AppTheme.accentBlue,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            backgroundColor: Color(0xFF1a1a2e),
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      distancePainter.layout();
      
      // Draw background for distance label
      final bgRect = Rect.fromLTWH(
        midX - distancePainter.width / 2 - 4,
        midY - distancePainter.height / 2 - 2,
        distancePainter.width + 8,
        distancePainter.height + 4,
      );
      final bgPaint = Paint()
        ..color = const Color(0xFF1a1a2e)
        ..style = PaintingStyle.fill;
      canvas.drawRRect(
        RRect.fromRectAndRadius(bgRect, const Radius.circular(4)),
        bgPaint,
      );
      
      distancePainter.paint(
        canvas,
        Offset(midX - distancePainter.width / 2, midY - distancePainter.height / 2),
      );
    }

    // Draw scan ESP32 position
    if (scanPosition != null) {
      final scanX = centerX + (scanPosition!["x"]! * scale);
      final scanY = centerY - (scanPosition!["y"]! * scale);
      
      _drawESP32Device(canvas, scanX, scanY, "SCAN", AppTheme.accentCyan);
    }

    // Draw drive ESP32 position
    if (drivePosition != null) {
      final driveX = centerX + (drivePosition!["x"]! * scale);
      final driveY = centerY - (drivePosition!["y"]! * scale);
      
      _drawESP32Device(canvas, driveX, driveY, "DRIVE", AppTheme.accentGreen);
    }

    // Draw devices
    for (int i = 0; i < devices.length; i++) {
      final device = devices[i] as Map<String, dynamic>;
      final x = (device["x"] ?? 0.0) as double;
      final y = (device["y"] ?? 0.0) as double;

      // Convert to canvas coordinates (flip Y axis)
      final canvasX = centerX + (x * scale);
      final canvasY = centerY - (y * scale);

      // Draw distance line from drive ESP32 to device (if drive position exists)
      if (drivePosition != null) {
        final driveX = centerX + (drivePosition!["x"]! * scale);
        final driveY = centerY - (drivePosition!["y"]! * scale);
        
        final linePaint = Paint()
          ..color = AppTheme.accentGreen.withOpacity(0.3)
          ..strokeWidth = 1.5;
        canvas.drawLine(
          Offset(driveX, driveY),
          Offset(canvasX, canvasY),
          linePaint,
        );
      }

      // Draw device point with glow
      final deviceGlow = Paint()
        ..color = AppTheme.warningOrange.withOpacity(0.3)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(
        Offset(canvasX, canvasY),
        10,
        deviceGlow,
      );
      
      final devicePaint = Paint()
        ..color = AppTheme.warningOrange
        ..style = PaintingStyle.fill;
      canvas.drawCircle(
        Offset(canvasX, canvasY),
        6,
        devicePaint,
      );

      // Draw device label
      final name = device["ssid"] ?? device["name"] ?? "Device ${i + 1}";
      final labelPainter = TextPainter(
        text: TextSpan(
          text: name.length > 12 ? "${name.substring(0, 12)}..." : name,
          style: const TextStyle(
            color: AppTheme.warningOrange,
            fontSize: 10,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      labelPainter.layout();
      labelPainter.paint(
        canvas,
        Offset(canvasX - labelPainter.width / 2, canvasY - 22),
      );
    }
  }

  void _drawMovementPath(Canvas canvas, double centerX, double centerY, 
      List<Map<String, dynamic>> history, Color color) {
    if (history.length < 2) return;

    final pathPaint = Paint()
      ..color = color.withOpacity(0.4)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final path = Path();
    
    for (int i = 0; i < history.length; i++) {
      final point = history[i];
      final x = centerX + (point["x"]! * scale);
      final y = centerY - (point["y"]! * scale);
      
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    
    canvas.drawPath(path, pathPaint);

    // Draw position dots
    for (int i = 0; i < history.length; i++) {
      final point = history[i];
      final x = centerX + (point["x"]! * scale);
      final y = centerY - (point["y"]! * scale);
      
      final dotPaint = Paint()
        ..color = color.withOpacity(0.6)
        ..style = PaintingStyle.fill;
      
      canvas.drawCircle(Offset(x, y), 3, dotPaint);
    }
  }

  void _drawESP32Device(Canvas canvas, double x, double y, String label, Color color) {
    // Draw glow
    final glowPaint = Paint()
      ..color = color.withOpacity(0.3)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(x, y), 16, glowPaint);

    // Draw main circle
    final mainPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(x, y), 10, mainPaint);

    // Draw label
    final textPainter = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(x - textPainter.width / 2, y + 20),
    );
  }

  double _calculateDistance(double x1, double y1, double x2, double y2) {
    return ((x2 - x1) * (x2 - x1) + (y2 - y1) * (y2 - y1)).abs();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}


import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../app_state.dart';

class ActivityLogTab extends StatelessWidget {
  const ActivityLogTab({super.key});

  Color _getLogLevelColor(String level) {
    switch (level.toUpperCase()) {
      case 'ERROR':
        return AppTheme.errorRed;
      case 'WARNING':
        return AppTheme.warningOrange;
      case 'SUCCESS':
        return AppTheme.accentGreen;
      case 'INFO':
      default:
        return AppTheme.accentCyan;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("ACTIVITY LOG"),
        actions: [
          IconButton(
            icon: const Icon(Icons.clear_all),
            onPressed: () {
              context.read<AppState>().refreshActivityLogs();
            },
            tooltip: "Clear Log",
          ),
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: () {},
            tooltip: "Export Log",
          ),
        ],
      ),
      body: Column(
        children: [
          // Log Filter Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
              children: [
                _buildLogFilter("ALL", true),
                const SizedBox(width: 8),
                _buildLogFilter("INFO", false),
                const SizedBox(width: 8),
                _buildLogFilter("WARN", false),
                const SizedBox(width: 8),
                _buildLogFilter("ERROR", false),
              ],
            ),
          ),
          
          // Terminal-style Log View
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: AppTheme.primaryDark,
              ),
              child: Consumer<AppState>(
                builder: (context, appState, child) {
                  final logs = appState.activityLogs;
                  
                  if (logs.isEmpty) {
                    return const Center(
                      child: Text(
                        "No logs available. Connect to device to see activity.",
                        style: TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                    );
                  }
                  
                  return ListView.builder(
                    reverse: true, // Newest first
                    itemCount: logs.length,
                    itemBuilder: (context, index) {
                      return _buildLogEntry(logs[index]);
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogFilter(String label, bool isActive) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isActive
          ? AppTheme.accentCyan.withOpacity(0.2)
          : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isActive
            ? AppTheme.accentCyan.withOpacity(0.5)
            : AppTheme.textSecondary.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isActive ? AppTheme.accentCyan : AppTheme.textSecondary,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget _buildLogEntry(Map<String, dynamic> log) {
    final level = (log["level"] as String? ?? "INFO").toUpperCase();
    final color = _getLogLevelColor(level);
    final timestamp = log["timestamp"] as String? ?? "";
    final message = log["message"] as String? ?? "No message";

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.cardDark.withOpacity(0.5),
        borderRadius: BorderRadius.circular(8),
        border: Border(
          left: BorderSide(color: color, width: 3),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Level indicator
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(top: 6, right: 12),
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: AppTheme.neonGlow(color, blur: 4),
            ),
          ),
          
          // Log content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        level,
                        style: TextStyle(
                          color: color,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      timestamp,
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 11,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 13,
                    fontFamily: 'monospace',
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


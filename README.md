# AgniBot - ESP32 Control and Mapping System

A comprehensive Flutter application for controlling and monitoring ESP32 devices with real-time 2D mapping capabilities.

## Features

### 🎯 Core Functionality
- **ESP32 Device Control**: Remote control of drive and scan ESP32 devices
- **Real-time Status Monitoring**: Live connection status with automatic timeout detection
- **2D Mapping Visualization**: Interactive map showing device positions and WiFi network scanning
- **Connecting Lines**: Visual connections between ESP32 devices with distance labels
- **Activity Logging**: Comprehensive event tracking and debugging information

### 📱 Multi-Platform Support
- **Web Application**: Full-featured web app for desktop browsers
- **Android Support**: Native Android app (requires proper Android Studio setup)
- **Cross-Platform**: Flutter-based for consistent experience across devices

### 🗺️ Map Features
- **Grid-based Visualization**: 10x10 meter grid with coordinate system
- **Device Positioning**: Real-time ESP32 drive and scan location tracking
- **WiFi Network Mapping**: Visual representation of detected WiFi networks
- **Distance Measurements**: Accurate distance calculations between devices
- **Interactive Controls**: Pan, zoom, and map interaction capabilities

### 🔌 ESP32 Integration
- **Connection Detection**: Automatic detection when ESP32 devices connect/disconnect
- **Timeout Management**: 30-second automatic disconnection for inactive devices
- **Command Queue**: Reliable command transmission to ESP32 devices
- **Status Monitoring**: Real-time polling and status updates

## Architecture

### Frontend (Flutter)
- **Framework**: Flutter 3.38.5
- **State Management**: Custom AppState with real-time updates
- **UI Components**: Material Design with custom theming
- **Map Rendering**: CustomPainter for 2D visualization

### Backend (FastAPI)
- **Framework**: FastAPI with Python
- **Real-time Updates**: WebSocket support for live data
- **ESP32 Communication**: HTTP endpoints for device control
- **Data Processing**: RSSI to distance conversion and 2D mapping

## Installation & Setup

### Prerequisites
- Flutter SDK (3.38.5 or later)
- Python 3.8+ with pip
- Android Studio (for Android development)
- Chrome/Edge browser (for web version)

### Backend Setup
```bash
cd Server
pip install -r requirements.txt
python start_server.py
```

### Frontend Setup
```bash
# Web version
flutter run -d chrome --web-port=3000

# Android version
flutter run -d <device_id>
```

### Quick Start
1. Run the backend server: `python start_server.py`
2. Launch the web app: `flutter run -d chrome --web-port=3000`
3. Open browser to http://localhost:3000

## ESP32 Configuration

### Network Settings
- **Drive ESP32 IP**: 172.20.10.3
- **Scan ESP32 IP**: 172.20.10.3
- **Port**: 80
- **Timeout**: 2.0 seconds

### API Endpoints
- **Drive Command**: `/car/command/latest`
- **Scan Command**: `/command/latest`
- **Scan Data**: `/scan/data`
- **Status**: `/status`

## Usage

### Device Connection
1. Power on ESP32 devices
2. Enable USB debugging on Android devices
3. Launch the application
4. Monitor connection status in real-time

### Map Navigation
- **Pan**: Click and drag to move the map
- **Zoom**: Use mouse wheel or pinch gestures
- **Device Info**: Click on devices for detailed information
- **Distance Labels**: Automatic distance calculation between ESP32s

### Command Control
- **Movement Control**: Use arrow buttons or WASD keys
- **Scanning**: Trigger WiFi network scans
- **Status Monitoring**: Real-time device status updates

## Development

### Project Structure
```
agnibot/
├── lib/                    # Flutter frontend
│   ├── tabs/              # Application tabs
│   ├── theme/             # UI theming
│   └── api_service.dart   # API communication
├── Server/                # Python backend
│   ├── main.py           # FastAPI server
│   ├── mapper_2d.py      # 2D mapping logic
│   └── monitor.py        # Device monitoring
└── test_*.py             # Testing utilities
```

### Key Files
- `lib/tabs/mapping_tab.dart`: Map visualization and rendering
- `Server/main.py`: Backend API and ESP32 communication
- `Server/mapper_2d.py`: RSSI to 2D coordinate conversion
- `lib/app_state.dart`: Application state management

## Troubleshooting

### Common Issues
- **ESP32 Connection**: Check IP addresses and network connectivity
- **Android Build**: Ensure Android Studio and cmdline-tools are installed
- **Map Rendering**: Verify backend server is running and accessible
- **Timeout Issues**: Adjust timeout values in main.py

### Debug Commands
```bash
# Check Flutter devices
flutter devices

# Verify backend status
curl http://localhost:8000/status

# Test ESP32 connectivity
curl http://localhost:8000/test/esp32/drive
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Implement your changes
4. Test thoroughly
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Version History

- **v1.0.0**: Initial release with ESP32 control and mapping
- **v1.1.0**: Added timeout detection and connection management
- **v1.2.0**: Enhanced map visualization with distance labels

## Support

For issues and questions:
- Create an issue on GitHub
- Check the troubleshooting section
- Review the API documentation

---

**AgniBot** - Advanced ESP32 Control and Mapping System

import urllib.request
import json

# Send test scan data with realistic WiFi network names
scan_data = {
    "type": "WIFI",
    "results": [
        {"ssid": "HomeNetwork_5G", "rssi": -35, "channel": 36},
        {"ssid": "Office_WiFi", "rssi": -42, "channel": 6},
        {"ssid": "CoffeeShop_Guest", "rssi": -48, "channel": 11},
        {"ssid": "Neighbor_Network", "rssi": -55, "channel": 1},
        {"ssid": "PublicWiFi_Hotspot", "rssi": -62, "channel": 9},
        {"ssid": "Mobile_Hotspot", "rssi": -68, "channel": 3},
        {"ssid": "IoT_Devices", "rssi": -74, "channel": 8},
        {"ssid": "Guest_Network_2.4", "rssi": -78, "channel": 2},
        {"ssid": "SmartTV_Network", "rssi": -82, "channel": 4},
        {"ssid": "Security_Camera", "rssi": -85, "channel": 5},
        {"ssid": "Printer_WiFi", "rssi": -88, "channel": 7},
        {"ssid": "Gaming_Console", "rssi": -91, "channel": 10},
    ]
}

data = json.dumps(scan_data).encode('utf-8')
req = urllib.request.Request(
    'http://127.0.0.1:8000/scan/data',
    data=data,
    headers={'Content-Type': 'application/json'}
)

try:
    with urllib.request.urlopen(req) as response:
        print(f"Response: {response.read().decode()}")
    print("Test scan data with realistic WiFi networks sent successfully!")
except Exception as e:
    print(f"Error: {e}")

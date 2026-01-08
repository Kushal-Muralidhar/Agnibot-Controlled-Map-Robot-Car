import urllib.request
import json

print("=== Checking Mapped Scan Data ===")

try:
    with urllib.request.urlopen('http://127.0.0.1:8000/scan/data/mapped') as response:
        data = json.loads(response.read().decode())
        
        print(f"Scan type: {data.get('type', 'Unknown')}")
        print(f"Mapped: {data.get('mapped', False)}")
        print(f"Total devices: {len(data.get('results', []))}")
        
        if 'results' in data:
            print("\nDevice coordinates with distances:")
            for i, device in enumerate(data['results']):
                ssid = device.get('ssid', 'Unknown')
                rssi = device.get('rssi', 'N/A')
                distance = device.get('distance', 0)
                x = device.get('x', 0)
                y = device.get('y', 0)
                print(f"  {i+1:2d}. {ssid:<15} - RSSI: {rssi:>3} - Dist: {distance:>5.1f}m - Pos: ({x:>6.2f}, {y:>6.2f})")
                
except Exception as e:
    print(f"Error: {e}")

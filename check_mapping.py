import urllib.request
import json

print("=== Current Scan Data Analysis ===")

try:
    with urllib.request.urlopen('http://127.0.0.1:8000/scan/data/mapped') as response:
        data = json.loads(response.read().decode())
        
        print(f"Scan type: {data.get('type', 'Unknown')}")
        print(f"Total devices: {len(data.get('results', []))}")
        
        if 'results' in data:
            print("\nDevice coordinates:")
            for i, device in enumerate(data['results'][:5]):  # Show first 5
                ssid = device.get('ssid', 'Unknown')
                x = device.get('x', 0)
                y = device.get('y', 0)
                rssi = device.get('rssi', 'N/A')
                print(f"  {i+1}. {ssid} - RSSI: {rssi} - Position: ({x}, {y})")
                
except Exception as e:
    print(f"Error: {e}")

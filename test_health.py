import urllib.request
import json

print("=== Testing Backend Health ===")

try:
    # Test status endpoint
    with urllib.request.urlopen('http://127.0.0.1:8000/status') as response:
        status = json.loads(response.read().decode())
        print(f"✅ Status endpoint working: {status.get('scan_connected', 'unknown')}")
        
    # Test scan data endpoint  
    with urllib.request.urlopen('http://127.0.0.1:8000/scan/data/mapped') as response:
        data = json.loads(response.read().decode())
        if 'message' in data:
            print(f"📊 Scan data: {data['message']}")
        else:
            print(f"📊 Scan data: {len(data.get('results', []))} networks available")
            
    print("✅ Backend is running properly!")
    print(f"🌐 Frontend should be available at: http://127.0.0.1:52829")
    
except Exception as e:
    print(f"❌ Error testing backend: {e}")

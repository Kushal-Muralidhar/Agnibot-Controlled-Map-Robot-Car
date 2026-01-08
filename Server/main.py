from fastapi import FastAPI, HTTPException, Request
from pydantic import BaseModel
from fastapi.middleware.cors import CORSMiddleware
import httpx
import asyncio
from datetime import datetime
import math
import random
import time

app = FastAPI()

# Add middleware to log all requests
@app.middleware("http")
async def log_requests(request: Request, call_next):
    timestamp = datetime.now().strftime("%H:%M:%S")
    print(f"[{timestamp}] {request.method} {request.url.path} from {request.client.host if request.client else 'unknown'}")
    response = await call_next(request)
    return response
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],   # allow all for development
    allow_credentials=True,
    allow_methods=["*"],   # allow POST, GET, OPTIONS, etc.
    allow_headers=["*"],
)

# ---------------- CONFIGURATION ----------------
ESP32_DRIVE_IP = "172.20.10.3"
ESP32_SCAN_IP = "172.20.10.3"  # Can be different if you have separate ESP32s
ESP32_PORT = 80
ESP32_TIMEOUT = 2.0  # seconds

# ---------------- STATE ----------------
state = {
    "drive_connected": False,
    "scan_connected": False,
    "current_mode": "IDLE",
    "scan_state": "IDLE",
    "last_command": "NONE",
    "pending_command": "NONE",  # Command waiting for scan ESP32 to poll
    "pending_car_command": "NONE",  # Command waiting for drive ESP32 to poll
    "last_scan_data": None,  # Store latest scan data
    "esp32_drive_ip": ESP32_DRIVE_IP,
    "esp32_scan_ip": ESP32_SCAN_IP,
    "drive_last_seen": 0,  # Timestamp when drive ESP32 last polled
    "scan_last_seen": 0,   # Timestamp when scan ESP32 last polled
}

# ---------------- HELPER FUNCTIONS ----------------
def check_timeouts():
    """Check if ESP32s have timed out and mark as disconnected"""
    current_time = time.time()
    timeout_seconds = 30  # 30 seconds timeout
    
    # Check scan ESP32 timeout
    if state["scan_connected"] and (current_time - state["scan_last_seen"]) > timeout_seconds:
        state["scan_connected"] = False
        print(f"[ESP32] *** Scan ESP32 DISCONNECTED! (timeout after {timeout_seconds}s)")
    
    # Check drive ESP32 timeout
    if state["drive_connected"] and (current_time - state["drive_last_seen"]) > timeout_seconds:
        state["drive_connected"] = False
        print(f"[ESP32] *** Drive ESP32 DISCONNECTED! (timeout after {timeout_seconds}s)")

# ---------------- MODELS ----------------
class Command(BaseModel):
    command: str

class ScanData(BaseModel):
    device: str = None
    type: str = None
    results: list = None
    
    class Config:
        extra = "allow"  # Allow extra fields from ESP32

# ---------------- HELPER FUNCTIONS ----------------
# Note: ESP32 is a CLIENT that polls the server, not a server itself
# So we don't need to send requests TO the ESP32

def rssi_to_distance(rssi):
    """Convert RSSI to approximate distance in meters"""
    # More realistic RSSI to distance mapping
    # Based on typical WiFi signal strength at different distances
    
    if rssi >= -30:
        return 0.5  # Very close (0.5m)
    elif rssi >= -40:
        return 1.0  # 1 meter
    elif rssi >= -50:
        return 2.0  # 2 meters
    elif rssi >= -60:
        return 5.0  # 5 meters
    elif rssi >= -70:
        return 10.0  # 10 meters
    elif rssi >= -80:
        return 20.0  # 20 meters
    elif rssi >= -90:
        return 40.0  # 40 meters
    else:
        return 60.0  # 60+ meters (far away)

def map_to_2d(devices):
    """Map devices to 2D coordinates around the scanner"""
    mapped_devices = []
    
    for i, device in enumerate(devices):
        # Calculate distance from RSSI
        rssi = device.get('rssi', -70)
        distance = rssi_to_distance(rssi)
        
        # Map to 2D coordinates in a circle around the scanner
        # Use angle based on device index to distribute them
        angle = (2 * math.pi * i) / len(devices)
        
        # Add some randomness to make it more realistic
        angle += random.uniform(-0.3, 0.3)
        
        # Calculate x, y coordinates
        x = distance * math.cos(angle)
        y = distance * math.sin(angle)
        
        mapped_device = device.copy()
        mapped_device['distance'] = distance
        mapped_device['x'] = round(x, 2)
        mapped_device['y'] = round(y, 2)
        mapped_devices.append(mapped_device)
    
    return mapped_devices

async def check_esp32_reachable(ip: str, port: int = ESP32_PORT) -> bool:
    """Check if ESP32 is reachable at the given IP"""
    try:
        async with httpx.AsyncClient(timeout=ESP32_TIMEOUT) as client:
            response = await client.get(f"http://{ip}:{port}/status")
            return response.status_code == 200
    except:
        return False

# ---------------- ENDPOINTS ----------------

@app.get("/status")
async def get_status():
    """Get current server status and ESP32 connection state"""
    # Check for timeouts before returning status
    check_timeouts()
    return state

@app.get("/test/esp32/drive")
async def test_drive_esp32():
    """Test if drive ESP32 is reachable"""
    is_reachable = await check_esp32_reachable(ESP32_DRIVE_IP)
    return {
        "ok": is_reachable,
        "ip": ESP32_DRIVE_IP,
        "port": ESP32_PORT,
        "reachable": is_reachable,
        "message": f"Drive ESP32 is {'reachable' if is_reachable else 'not reachable'} at {ESP32_DRIVE_IP}:{ESP32_PORT}"
    }

@app.get("/test/esp32/scan")
async def test_scan_esp32():
    """Test if scan ESP32 is reachable"""
    is_reachable = await check_esp32_reachable(ESP32_SCAN_IP)
    return {
        "ok": is_reachable,
        "ip": ESP32_SCAN_IP,
        "port": ESP32_PORT,
        "reachable": is_reachable,
        "message": f"Scan ESP32 is {'reachable' if is_reachable else 'not reachable'} at {ESP32_SCAN_IP}:{ESP32_PORT}"
    }

@app.post("/connect/drive")
async def connect_drive_esp32():
    """Connect drive ESP32"""
    is_reachable = await check_esp32_reachable(ESP32_DRIVE_IP)
    
    if is_reachable:
        state["drive_connected"] = True
        return {"ok": True, "message": f"Drive ESP32 connected at {ESP32_DRIVE_IP}", "reachable": True}
    else:
        # Mark as disconnected if not reachable
        state["drive_connected"] = False
        return {"ok": False, "message": f"Drive ESP32 not reachable at {ESP32_DRIVE_IP}", "reachable": False}

@app.post("/connect/scan")
async def connect_scan():
    """Check and connect to scan ESP32"""
    # Try to reach ESP32 to verify it's online
    is_reachable = await check_esp32_reachable(ESP32_SCAN_IP)
    
    if is_reachable:
        state["scan_connected"] = True
        return {"ok": True, "message": f"Scan ESP32 connected at {ESP32_SCAN_IP}", "reachable": True}
    else:
        # Mark as disconnected if not reachable
        state["scan_connected"] = False
        return {"ok": False, "message": f"Scan ESP32 not reachable at {ESP32_SCAN_IP}", "reachable": False}

@app.get("/command/latest")
async def get_latest_command():
    """Scan ESP32 polls this endpoint to get the latest scan command"""
    # Update last seen timestamp
    state["scan_last_seen"] = time.time()
    
    # If ESP32 is polling, it's connected - mark it as connected
    if not state["scan_connected"]:
        state["scan_connected"] = True
        print(f"[ESP32] *** Scan ESP32 CONNECTED! (polled /command/latest)")
    else:
        print(f"[ESP32] Scan ESP32 polling /command/latest (connected)")
    
    # Return the pending command, then clear it
    cmd = state["pending_command"]
    if cmd != "NONE":
        print(f"[ESP32] Returning command to ESP32: {cmd}")
        state["pending_command"] = "NONE"  # Clear after reading
    else:
        print(f"[ESP32] No pending command (returning NONE)")
    
    return {"command": cmd}

@app.get("/car/command/latest")
async def get_latest_car_command():
    """Drive ESP32 polls this endpoint to get the latest movement command"""
    # Update last seen timestamp
    state["drive_last_seen"] = time.time()
    
    # If ESP32 is polling, it's connected - mark it as connected
    if not state["drive_connected"]:
        state["drive_connected"] = True
        print(f"[ESP32] *** Drive ESP32 CONNECTED! (polled /car/command/latest)")
    else:
        print(f"[ESP32] Drive ESP32 polling /car/command/latest (connected)")
    
    # Return the pending car command, then clear it
    cmd = state["pending_car_command"]
    if cmd != "NONE":
        state["pending_car_command"] = "NONE"  # Clear after reading
    
    return {"command": cmd}

@app.post("/command")
async def send_command(cmd: Command):
    """Store command for scan ESP32 to poll"""
    state["last_command"] = cmd.command
    state["pending_command"] = cmd.command  # Store for scan ESP32 to poll
    
    print(f"[SERVER] Command queued: '{cmd.command}' (ESP32 will pick up on next poll)")
    
    # Update local state
    if cmd.command == "SCAN_WIFI":
        state["current_mode"] = "SCANNING_WIFI"
        state["scan_state"] = "RUNNING"
    elif cmd.command == "SCAN_BLE":
        state["current_mode"] = "SCANNING_BLE"
        state["scan_state"] = "RUNNING"
    elif cmd.command == "STOP_SCAN":
        state["scan_state"] = "STOPPED"
        state["current_mode"] = "IDLE"
    
    return {"ok": True, "message": f"Command '{cmd.command}' queued for scan ESP32"}

@app.post("/car/command")
async def send_car_command(cmd: Command):
    """Store command for drive ESP32 to poll"""
    state["last_command"] = cmd.command
    state["pending_car_command"] = cmd.command  # Store for drive ESP32 to poll
    
    # Update local state
    if cmd.command in ["FORWARD", "BACKWARD", "LEFT", "RIGHT"]:
        state["current_mode"] = "MOVING"
    elif cmd.command == "STOP":
        state["current_mode"] = "IDLE"
    
    return {"ok": True, "message": f"Command '{cmd.command}' queued for drive ESP32"}

@app.get("/scan/data")
async def get_scan_data():
    """Get the latest scan data received from ESP32"""
    if state["last_scan_data"] is None:
        return {"message": "No scan data available yet"}
    return state["last_scan_data"]

@app.get("/scan/data/mapped")
async def get_mapped_scan_data():
    """Get the latest scan data with 2D mapping coordinates"""
    if state["last_scan_data"] is None:
        return {"message": "No scan data available yet", "mapped": False}
    
    data = state["last_scan_data"]
    if data.get("mapped", False):
        return data
    else:
        return data

@app.post("/scan/data")
async def receive_scan_data(data: dict):
    """ESP32 sends scan data here (accepts any JSON structure)"""
    # If ESP32 is sending data, it's connected - mark it as connected
    if not state["scan_connected"]:
        state["scan_connected"] = True
        print(f"[ESP32] *** Scan ESP32 CONNECTED! (sent scan data)")
    
    state["scan_state"] = "IDLE"  # Scan complete
    state["current_mode"] = "IDLE"
    
    device_count = len(data.get('results', []))
    scan_type = data.get('type', 'UNKNOWN')
    print(f"[ESP32] *** Received scan data: {scan_type} scan with {device_count} devices")
    
    # Process scan data: convert RSSI to distance and map to 2D
    processed_data = process_scan_data(data)
    
    # Store the processed scan data
    state["last_scan_data"] = processed_data
    
    return {"ok": True, "message": "Scan data received and processed"}

def process_scan_data(data: dict) -> dict:
    """Process scan data: convert RSSI to distance and map to 2D coordinates"""
    if "results" not in data or not isinstance(data["results"], list):
        return data
    
    # Process each device: convert RSSI to distance and map to 2D
    devices_with_distance = []
    for device in data["results"]:
        device_copy = device.copy()
        
        # Convert RSSI to distance if RSSI is present
        if "rssi" in device_copy:
            rssi_value = device_copy["rssi"]
            distance = rssi_to_distance(rssi_value)
            device_copy["distance"] = distance
        elif "distance" not in device_copy:
            # If no RSSI or distance, set default distance
            device_copy["distance"] = 5.0  # Default 5 meters
        
        devices_with_distance.append(device_copy)
    
    # Map devices to 2D coordinates
    mapped_devices = map_to_2d(devices_with_distance)
    
    # Return processed data with mapped coordinates
    processed = data.copy()
    processed["results"] = mapped_devices
    processed["mapped"] = True  # Flag to indicate data has been mapped
    
    return processed

if __name__ == "__main__":
    import uvicorn
    # Bind to 0.0.0.0 to accept connections from any interface
    uvicorn.run(app, host="0.0.0.0", port=8000)

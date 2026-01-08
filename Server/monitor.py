#!/usr/bin/env python3
"""
Monitor script to check server and ESP32 connectivity
"""
import httpx
import time
import sys

SERVER_URL = "http://127.0.0.1:8000"
ESP32_IP = "172.20.10.2"
ESP32_PORT = 80

def check_server():
    """Check if the server is running"""
    try:
        response = httpx.get(f"{SERVER_URL}/status", timeout=2)
        if response.status_code == 200:
            data = response.json()
            print("[OK] Server is running")
            print(f"    Drive Connected: {data.get('drive_connected', False)}")
            print(f"    Scan Connected: {data.get('scan_connected', False)}")
            print(f"    Current Mode: {data.get('current_mode', 'UNKNOWN')}")
            print(f"    Last Command: {data.get('last_command', 'NONE')}")
            return True
    except Exception as e:
        print(f"[ERROR] Server is not responding: {e}")
        return False

def check_esp32():
    """Check if ESP32 is reachable"""
    try:
        response = httpx.get(f"http://{ESP32_IP}:{ESP32_PORT}/status", timeout=2)
        if response.status_code == 200:
            print(f"[OK] ESP32 is online at {ESP32_IP}:{ESP32_PORT}")
            return True
    except httpx.ConnectTimeout:
        print(f"[WAIT] ESP32 at {ESP32_IP}:{ESP32_PORT} - Not reachable (timeout)")
        return False
    except httpx.ConnectError:
        print(f"[WAIT] ESP32 at {ESP32_IP}:{ESP32_PORT} - Not reachable (connection error)")
        return False
    except Exception as e:
        print(f"[ERROR] ESP32 check error: {e}")
        return False

if __name__ == "__main__":
    print("=" * 50)
    print("AgniBot System Monitor")
    print("=" * 50)
    print()
    
    server_ok = check_server()
    print()
    esp32_ok = check_esp32()
    print()
    
    if server_ok and esp32_ok:
        print("[OK] All systems operational!")
    elif server_ok:
        print("[WAIT] Server is running, waiting for ESP32...")
    else:
        print("[ERROR] Server is not running. Please start it first.")
    
    print("=" * 50)


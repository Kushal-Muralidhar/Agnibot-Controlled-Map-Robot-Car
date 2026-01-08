#!/usr/bin/env python3
"""
Start script for the AgniBot server
Run this to start the FastAPI server that communicates with ESP32
"""
import uvicorn

if __name__ == "__main__":
    # Bind to 0.0.0.0 to accept connections from any interface
    # This allows connections from Flutter app and ESP32
    print("Starting AgniBot server on http://0.0.0.0:8000")
    print("Server will be accessible at:")
    print("  - http://127.0.0.1:8000 (localhost)")
    print("  - http://172.20.10.1:8000 (network)")
    print("ESP32 Configuration:")
    print("  - Drive ESP32 IP: 172.20.10.3")
    print("  - Scan ESP32 IP: 172.20.10.3")
    print("\nPress Ctrl+C to stop the server\n")
    
    uvicorn.run(
        "main:app",
        host="0.0.0.0",
        port=8000,
        reload=True,  # Auto-reload on code changes
        log_level="info"
    )










# ESP32 Bluetooth Door Lock

This Arduino sketch implements a Bluetooth-controlled door lock system using ESP32's built-in Bluetooth module.

## Features

- Automatic Bluetooth connection (device is discoverable as "DoorLockESP32")
- Relay control for door lock mechanism
- Status LED indication
- Command-based control via Bluetooth Serial
- Auto-lock after 5 seconds for security

## Hardware Requirements

- ESP32 development board
- Relay module (connected to GPIO 12)
- Power supply for ESP32
- Door lock mechanism (solenoid, motor, etc.) connected to relay

## Pin Configuration

- GPIO 12: Relay control (active low)
- GPIO 2: Status LED (built-in LED)

## Supported Commands

Send these commands via Bluetooth (end with newline `\n`):

- `UNLOCK` - Unlock the door for 5 seconds
- `LOCK` - Lock the door immediately
- `STATUS` - Get current lock status

## Response Messages

The ESP32 responds with:

- `DOOR_UNLOCKED` - Door unlocked successfully
- `DOOR_LOCKED` - Door locked successfully
- `STATUS:LOCKED` or `STATUS:UNLOCKED` - Current status
- `UNKNOWN_COMMAND` - Invalid command received

## Setup Instructions

1. Install Arduino IDE
2. Install ESP32 board support
3. Install BluetoothSerial library
4. Upload this sketch to your ESP32
5. Power on the ESP32
6. Use the Flutter app to scan and connect to "DoorLockESP32"

## Connection

The ESP32 automatically becomes discoverable after startup. The Flutter app can scan for Bluetooth devices and connect using the Serial Port Profile (SPP).

## Security Notes

- This implementation uses basic Bluetooth without encryption
- For production use, consider adding authentication and encryption
- The auto-lock feature provides basic security by not keeping the door unlocked indefinitely

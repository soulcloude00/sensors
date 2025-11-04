#include <BluetoothSerial.h>

// Bluetooth Serial object
BluetoothSerial SerialBT;

// Pin definitions
#define RELAY_PIN 12  // GPIO pin connected to relay module
#define LED_PIN 2     // Built-in LED for status indication

// Device name for Bluetooth discovery
#define DEVICE_NAME "DoorLockESP32"

// Variables
bool isConnected = false;
String receivedData = "";

void setup() {
  // Initialize serial for debugging
  Serial.begin(115200);
  Serial.println("ESP32 Door Lock Starting...");

  // Initialize pins
  pinMode(RELAY_PIN, OUTPUT);
  pinMode(LED_PIN, OUTPUT);
  digitalWrite(RELAY_PIN, HIGH); // Relay off (assuming active low)
  digitalWrite(LED_PIN, LOW);    // LED off

  // Initialize Bluetooth
  if (!SerialBT.begin(DEVICE_NAME)) {
    Serial.println("Bluetooth initialization failed!");
    while (1); // Stay here if Bluetooth fails
  }

  Serial.println("Bluetooth initialized. Device name: " + String(DEVICE_NAME));
  Serial.println("Waiting for connection...");
}

void loop() {
  // Check Bluetooth connection status
  if (SerialBT.hasClient()) {
    if (!isConnected) {
      isConnected = true;
      Serial.println("Device connected!");
      digitalWrite(LED_PIN, HIGH); // Turn on LED when connected
    }
  } else {
    if (isConnected) {
      isConnected = false;
      Serial.println("Device disconnected!");
      digitalWrite(LED_PIN, LOW); // Turn off LED when disconnected
      digitalWrite(RELAY_PIN, HIGH); // Ensure relay is off when disconnected
    }
  }

  // Read data from Bluetooth if available
  if (SerialBT.available()) {
    char incomingChar = SerialBT.read();
    receivedData += incomingChar;

    // Check for complete command (assuming commands end with newline)
    if (incomingChar == '\n') {
      receivedData.trim(); // Remove whitespace
      processCommand(receivedData);
      receivedData = ""; // Clear buffer
    }
  }

  delay(10); // Small delay to prevent overwhelming the loop
}

void processCommand(String command) {
  Serial.println("Received command: " + command);

  if (command == "UNLOCK") {
    unlockDoor();
    SerialBT.println("DOOR_UNLOCKED");
  } else if (command == "LOCK") {
    lockDoor();
    SerialBT.println("DOOR_LOCKED");
  } else if (command == "STATUS") {
    String status = digitalRead(RELAY_PIN) == LOW ? "UNLOCKED" : "LOCKED";
    SerialBT.println("STATUS:" + status);
  } else {
    SerialBT.println("UNKNOWN_COMMAND");
  }
}

void unlockDoor() {
  digitalWrite(RELAY_PIN, LOW); // Activate relay (assuming active low)
  Serial.println("Door unlocked");
  delay(5000); // Keep unlocked for 5 seconds
  digitalWrite(RELAY_PIN, HIGH); // Deactivate relay
  Serial.println("Door auto-locked after timeout");
}

void lockDoor() {
  digitalWrite(RELAY_PIN, HIGH); // Deactivate relay
  Serial.println("Door locked");
}

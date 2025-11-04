import 'package:bluetooth_classic/bluetooth_classic.dart';
import 'package:logger/logger.dart';

class BluetoothService {
  final BluetoothClassic _bluetooth = BluetoothClassic();
  final Logger _logger = Logger();

  Future<bool> connect(String address) async {
    try {
      await _bluetooth.connect(address, "00001101-0000-1000-8000-00805F9B34FB"); // SPP UUID
      return true;
    } catch (e) {
      _logger.e('Error connecting to device: $e');
      return false;
    }
  }

  Future<bool> sendCommand(String command) async {
    try {
      await _bluetooth.write('$command\n');
      return true;
    } catch (e) {
      _logger.e('Error sending command: $e');
      return false;
    }
  }

  void dispose() {
    _bluetooth.disconnect();
  }

  Future<List<String>> getPairedDevices() async {
    try {
      List devices = await _bluetooth.getPairedDevices();
      return devices.map((device) => device.address as String).toList();
    } catch (e) {
      _logger.e('Error getting paired devices: $e');
      return [];
    }
  }
}

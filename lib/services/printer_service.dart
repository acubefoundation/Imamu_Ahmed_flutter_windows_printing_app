import 'package:dart_serial_port/dart_serial_port.dart';
import 'dart:typed_data';

class PrinterService {
  Future<List<String>> getAvailablePorts() async {
    // List all available serial ports
    return SerialPort.availablePorts;
  }

  Future<void> printTestReceipt(String portName) async {
    final port = SerialPort(portName);
    if (!port.openReadWrite()) {
      throw Exception('Failed to open port: $portName');
    }
    try {
      // ESC/POS commands for a simple receipt
      final List<int> commands = [
        0x1B, 0x40, // Initialize printer
        ...'*** Test Receipt ***\n'.codeUnits,
        ...'Hello from Flutter Desktop!\n'.codeUnits,
        ...'-------------------------\n'.codeUnits,
        ...'Thank you!\n\n\n'.codeUnits,
        0x1D, 0x56, 0x41, 0x10, // Cut (may be ignored by some printers)
      ];
      final written = port.write(Uint8List.fromList(commands));
      if (written != commands.length) {
        throw Exception('Failed to write all bytes to printer');
      }
    } finally {
      port.close();
    }
  }
}

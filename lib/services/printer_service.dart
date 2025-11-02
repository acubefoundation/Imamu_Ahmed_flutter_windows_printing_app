import 'package:flutter_libserialport/flutter_libserialport.dart';
import 'dart:typed_data';

class PrinterService {
  Future<List<String>> getAvailablePorts() async {
    // List all available serial ports
    return SerialPort.availablePorts;
  }

  String getPortInfo(String portName) {
    final port = SerialPort(portName);
    return '''
Port: $portName
Description: ${port.description ?? 'N/A'}
Manufacturer: ${port.manufacturer ?? 'N/A'}
Serial Number: ${port.serialNumber ?? 'N/A'}
Product Name: ${port.productName ?? 'N/A'}
''';
  }

  Future<void> printPlainText(String portName, {int baudRate = 9600}) async {
    final port = SerialPort(portName);

    // Configure port settings
    final config = SerialPortConfig();
    config.baudRate = baudRate;
    config.bits = 8;
    config.stopBits = 1;
    config.parity = SerialPortParity.none;
    config.setFlowControl(SerialPortFlowControl.none);
    port.config = config;

    if (!port.openReadWrite()) {
      throw Exception(
        'Failed to open port: $portName - ${SerialPort.lastError}',
      );
    }

    try {
      // Send VERY simple plain text with lots of line feeds
      final text = 'HELLO PRINTER\r\n\r\n\r\n\r\n\r\n\r\n\r\n\r\n\r\n\r\n';
      final data = Uint8List.fromList(text.codeUnits);

      // Send byte by byte
      int totalWritten = 0;
      for (int i = 0; i < data.length; i++) {
        final written = port.write(Uint8List.fromList([data[i]]));
        totalWritten += written;
        await Future.delayed(const Duration(milliseconds: 5));
      }

      await Future.delayed(const Duration(milliseconds: 500));

      if (totalWritten != data.length) {
        throw Exception(
          'Failed to write all bytes (wrote $totalWritten of ${data.length} bytes)',
        );
      }
    } finally {
      port.close();
    }
  }

  Future<void> printTestReceipt(String portName, {int baudRate = 9600}) async {
    final port = SerialPort(portName);

    // Configure port settings (typical for thermal printers)
    final config = SerialPortConfig();
    config.baudRate = baudRate;
    config.bits = 8;
    config.stopBits = 1;
    config.parity = SerialPortParity.none;
    config.setFlowControl(SerialPortFlowControl.none);
    port.config = config;

    if (!port.openReadWrite()) {
      throw Exception(
        'Failed to open port: $portName - ${SerialPort.lastError}',
      );
    }

    try {
      // ESC/POS commands for a simple receipt
      final List<int> commands = [
        0x1B, 0x40, // ESC @ - Initialize printer
        0x1B, 0x61, 0x01, // ESC a 1 - Center align
        0x1B, 0x45, 0x01, // ESC E 1 - Bold on
        ...'TEST RECEIPT\n'.codeUnits,
        0x1B, 0x45, 0x00, // ESC E 0 - Bold off
        0x1B, 0x61, 0x00, // ESC a 0 - Left align
        ...'\n'.codeUnits,
        ...'Hello from Flutter!\n'.codeUnits,
        ...'Windows Printing App\n'.codeUnits,
        ...'------------------------\n'.codeUnits,
        ...'Thank you!\n'.codeUnits,
        ...'\n\n\n\n\n\n'.codeUnits, // Extra line feeds to push paper out
        0x1B, 0x64, 0x05, // ESC d 5 - Feed 5 lines
      ];

      // Send data in small chunks to avoid buffer overflow
      final data = Uint8List.fromList(commands);
      const chunkSize = 1; // Send 1 byte at a time for maximum compatibility
      int totalWritten = 0;

      for (int i = 0; i < data.length; i += chunkSize) {
        final end = (i + chunkSize < data.length) ? i + chunkSize : data.length;
        final chunk = Uint8List.sublistView(data, i, end);
        final written = port.write(chunk);
        totalWritten += written;

        // Small delay between bytes to let printer process
        await Future.delayed(const Duration(milliseconds: 5));
      }

      // Give printer final time to process all data
      await Future.delayed(const Duration(milliseconds: 500));

      if (totalWritten != commands.length) {
        throw Exception(
          'Failed to write all bytes to printer (wrote $totalWritten of ${commands.length} bytes)',
        );
      }
    } finally {
      port.close();
    }
  }
}

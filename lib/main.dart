import 'package:flutter/material.dart';
import 'services/printer_service.dart';
import 'widgets/com_selector.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Windows Bluetooth Printer',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      home: const PrinterHomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class PrinterHomePage extends StatefulWidget {
  const PrinterHomePage({super.key});

  @override
  State<PrinterHomePage> createState() => _PrinterHomePageState();
}

class _PrinterHomePageState extends State<PrinterHomePage> {
  final PrinterService _printerService = PrinterService();
  List<String> _ports = [];
  String? _selectedPort;
  int _selectedBaudRate =
      115200; // Default to 115200 for Bluetooth thermal printers
  bool _loading = false;
  String? _error;
  String? _success;

  final List<int> _baudRates = [9600, 19200, 38400, 57600, 115200];

  @override
  void initState() {
    super.initState();
    _loadPorts();
  }

  Future<void> _loadPorts() async {
    setState(() {
      _loading = true;
      _error = null;
      _success = null;
    });
    try {
      final ports = await _printerService.getAvailablePorts();
      setState(() {
        _ports = ports;
        if (ports.isNotEmpty) {
          _selectedPort = ports.first;
        }
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load COM ports: $e';
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  Future<void> _printTest() async {
    if (_selectedPort == null) return;
    setState(() {
      _loading = true;
      _error = null;
      _success = null;
    });
    try {
      await _printerService.printTestReceipt(
        _selectedPort!,
        baudRate: _selectedBaudRate,
      );
      setState(() {
        _success = 'Test receipt sent successfully at $_selectedBaudRate baud!';
      });
    } catch (e) {
      setState(() {
        _error = 'Error: $e';
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  Future<void> _printPlainText() async {
    if (_selectedPort == null) return;
    setState(() {
      _loading = true;
      _error = null;
      _success = null;
    });
    try {
      await _printerService.printPlainText(
        _selectedPort!,
        baudRate: _selectedBaudRate,
      );
      setState(() {
        _success = 'Plain text sent successfully at $_selectedBaudRate baud!';
      });
    } catch (e) {
      setState(() {
        _error = 'Error: $e';
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  void _showPortInfo() {
    if (_selectedPort == null) return;
    final info = _printerService.getPortInfo(_selectedPort!);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Port Information'),
        content: Text(info),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SizedBox(
          width: 400,
          child: Card(
            elevation: 8,
            margin: const EdgeInsets.all(24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: Colors.blue.shade100, width: 2),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Bluetooth Printer Utility',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ComSelector(
                    ports: _ports,
                    selectedPort: _selectedPort,
                    onChanged: (val) => setState(() => _selectedPort = val),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<int>(
                    decoration: const InputDecoration(
                      labelText: 'Baud Rate',
                      border: OutlineInputBorder(),
                    ),
                    value: _selectedBaudRate,
                    items: _baudRates
                        .map(
                          (rate) => DropdownMenuItem(
                            value: rate,
                            child: Text('$rate'),
                          ),
                        )
                        .toList(),
                    onChanged: (val) =>
                        setState(() => _selectedBaudRate = val!),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.print),
                    label: const Text('Print ESC/POS Test'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 48),
                      textStyle: const TextStyle(fontSize: 16),
                    ),
                    onPressed: _loading || _selectedPort == null
                        ? null
                        : _printTest,
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.text_fields),
                    label: const Text('Print Plain Text Test'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 48),
                      textStyle: const TextStyle(fontSize: 16),
                    ),
                    onPressed: _loading || _selectedPort == null
                        ? null
                        : _printPlainText,
                  ),
                  if (_loading) ...[
                    const SizedBox(height: 16),
                    const Center(child: CircularProgressIndicator()),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 16),
                    Text(_error!, style: const TextStyle(color: Colors.red)),
                  ],
                  if (_success != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      _success!,
                      style: const TextStyle(color: Colors.green),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextButton(
                        onPressed: _loading ? null : _loadPorts,
                        child: const Text('Refresh Ports'),
                      ),
                      const SizedBox(width: 16),
                      TextButton(
                        onPressed: _selectedPort == null ? null : _showPortInfo,
                        child: const Text('Port Info'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

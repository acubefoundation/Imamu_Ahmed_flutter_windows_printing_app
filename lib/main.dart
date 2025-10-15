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
  bool _loading = false;
  String? _error;
  String? _success;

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
      await _printerService.printTestReceipt(_selectedPort!);
      setState(() {
        _success = 'Test receipt sent successfully!';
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
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.print),
                    label: const Text('Print Test'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 48),
                      textStyle: const TextStyle(fontSize: 18),
                    ),
                    onPressed: _loading || _selectedPort == null
                        ? null
                        : _printTest,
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
                  TextButton(
                    onPressed: _loading ? null : _loadPorts,
                    child: const Text('Refresh Ports'),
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

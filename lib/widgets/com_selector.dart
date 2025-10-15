import 'package:flutter/material.dart';

class ComSelector extends StatelessWidget {
  final List<String> ports;
  final String? selectedPort;
  final ValueChanged<String?> onChanged;

  const ComSelector({
    Key? key,
    required this.ports,
    required this.selectedPort,
    required this.onChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      decoration: const InputDecoration(
        labelText: 'Select COM Port',
        border: OutlineInputBorder(),
      ),
      value: selectedPort,
      items: ports
          .map((port) => DropdownMenuItem(
                value: port,
                child: Text(port),
              ))
          .toList(),
      onChanged: onChanged,
    );
  }
}

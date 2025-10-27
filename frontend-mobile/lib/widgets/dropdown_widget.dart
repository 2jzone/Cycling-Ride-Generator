import 'package:flutter/material.dart';

class DropdownWidget extends StatefulWidget {
  const DropdownWidget({super.key});

  @override
  State<DropdownWidget> createState() => _DropdownWidgetState();
}

class _DropdownWidgetState extends State<DropdownWidget> {
  final List<String> _options = ['Flutter', 'Dart', 'Mobile Development', 'UI/UX Design'];
  String? _selectedOption;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15), // MODIFICATION: Rounded corners
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          hint: const Row(
            children: [
              Icon(Icons.category, color: Colors.purple),
              SizedBox(width: 10),
              Text(
                'Choose your interest',
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            ],
          ),
          value: _selectedOption,
          isExpanded: true,
          icon: const Icon(Icons.arrow_drop_down, color: Colors.purple, size: 30),
          onChanged: (String? newValue) {
            setState(() {
              _selectedOption = newValue;
            });
            // Show a snackbar when selection changes
            if (newValue != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('You selected: $newValue'),
                  backgroundColor: Colors.purple,
                  duration: const Duration(seconds: 2),
                ),
              );
            }
          },
          items: _options.map<DropdownMenuItem<String>>((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Row(
                children: [
                  Icon(
                    _getIconForOption(value),
                    color: Colors.purple,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    value,
                    style: const TextStyle(fontSize: 16),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  IconData _getIconForOption(String option) {
    switch (option) {
      case 'Flutter':
        return Icons.flutter_dash;
      case 'Dart':
        return Icons.code;
      case 'Mobile Development':
        return Icons.phone_android;
      case 'UI/UX Design':
        return Icons.design_services;
      default:
        return Icons.help;
    }
  }
}
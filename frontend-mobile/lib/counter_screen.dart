// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'providers/theme_provider.dart';

// class CounterScreen extends StatefulWidget {
//   const CounterScreen({super.key});

//   @override
//   State<CounterScreen> createState() => _CounterScreenState();
// }

// class _CounterScreenState extends State<CounterScreen> {
//   int _counter = 0;

//   void _incrementCounter() {
//     setState(() {
//       _counter++;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     final themeProvider = Provider.of<ThemeProvider>(context);

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Ephemeral & App State'),
//         actions: [
//           Switch(
//             value: themeProvider.isDark,
//             onChanged: (_) => themeProvider.toggleTheme(),
//           )
//         ],
//       ),
//       body: Center(
//         child: Text(
//           'Counter: $_counter',
//           style: const TextStyle(fontSize: 24),
//         ),
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: _incrementCounter,
//         child: const Icon(Icons.add),
//       ),
//     );
//   }
// }

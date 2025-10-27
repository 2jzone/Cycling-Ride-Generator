import 'package:flutter/material.dart';


class ThemeProvider extends ChangeNotifier {
ThemeMode _mode = ThemeMode.system;
ThemeMode get mode => _mode;


void setMode(ThemeMode mode) {
_mode = mode;
notifyListeners();
}


void toggle() {
_mode = _mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
notifyListeners();
}


static ThemeData light = ThemeData(
colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
useMaterial3: true,
brightness: Brightness.light,
);


static ThemeData dark = ThemeData(
colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo, brightness: Brightness.dark),
useMaterial3: true,
brightness: Brightness.dark,
);
}

// import 'package:flutter/material.dart';

// class ThemeProvider with ChangeNotifier{
//   bool _isDark = false;
//   bool get isDark => _isDark;

//   void toggleTheme(){
//     _isDark = !_isDark;
//     notifyListeners();
//   }
// }
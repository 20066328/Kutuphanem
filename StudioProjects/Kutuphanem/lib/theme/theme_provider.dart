import 'package:flutter/material.dart';

class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode = true; // Uygulama varsayılan olarak Karanlık başlasın

  bool get isDarkMode => _isDarkMode;

  void toggleTheme(bool value) {
    _isDarkMode = value;
    notifyListeners(); // Bu kod, tuşa basılınca tüm uygulamayı anında yeniler!
  }
}
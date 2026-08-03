import 'package:flutter/material.dart';

extension ContextX on BuildContext {
  ColorScheme get cs => Theme.of(this).colorScheme;
  TextTheme get tt => Theme.of(this).textTheme;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  void hideKeyboard() {
    FocusScope.of(this).unfocus();
  }
}

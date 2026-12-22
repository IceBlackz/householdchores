import 'package:material_ui/material_ui.dart';

/// Red message with white text, which stays readable in light and dark mode.
SnackBar errorSnackBar(String message) => SnackBar(
  content: Text(message, style: const TextStyle(color: Colors.white)),
  backgroundColor: Colors.red.shade700,
);

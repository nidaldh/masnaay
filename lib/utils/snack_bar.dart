import 'package:flutter/material.dart';

// Removed import for 'package:mahaly/main.dart'; as mainContext is no longer used.

void successSnackBar(BuildContext context, String message) {
  // Added BuildContext parameter
  try {
    ScaffoldMessenger.of(context).showSnackBar(
      // Use the passed context
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  } catch (e) {
    // Consider logging the error e
    print('Error showing success snackbar: $e');
  }
}

void errorSnackBar(BuildContext context, String message) {
  // Added BuildContext parameter
  try {
    ScaffoldMessenger.of(context).showSnackBar(
      // Use the passed context
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  } catch (e) {
    // Consider logging the error e
    print('Error showing error snackbar: $e');
  }
}

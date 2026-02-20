import 'package:flutter/material.dart';
import 'package:mahaly/main.dart';

void successSnackBar(String message) {
  ScaffoldMessenger.of(mainContext).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: Colors.green,
    ),
  );
}

void errorSnackBar(String message) {
  ScaffoldMessenger.of(mainContext).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: Colors.red,
    ),
  );
}

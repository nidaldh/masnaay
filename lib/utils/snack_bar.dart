import 'package:flutter/material.dart';
import 'package:mahaly/main.dart';

void successSnackBar(String message) {
  try {
    ScaffoldMessenger.of(mainContext).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  } catch (e) {}
}

void errorSnackBar(String message) {
  try {
    ScaffoldMessenger.of(mainContext).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  } catch (e) {}
}

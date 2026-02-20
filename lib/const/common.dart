import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

final List<String> locations = [
  "فوق السدة",
  "المحل الصغير",
  "المحل الكبير",
  "مخزن البلد"
];

bool isMobileDevice(BuildContext context) {
  final isMobile = defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;
  return isMobile;
}

const String appTitle = 'محلي';

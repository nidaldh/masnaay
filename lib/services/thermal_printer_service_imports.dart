// Conditional imports for USB serial packages
// This file is imported conditionally based on platform

export 'package:usb_serial/usb_serial.dart' if (dart.library.html) 'thermal_printer_service_stub.dart';
export 'package:flutter_libserialport/flutter_libserialport.dart' if (dart.library.html) 'thermal_printer_service_stub.dart';


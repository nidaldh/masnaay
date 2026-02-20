// Stub file for web platform - USB serial packages are not available on web
// Web uses Web Serial API instead

import 'dart:typed_data';

// Stub classes to prevent compilation errors on web
class UsbSerial {
  static Future<List<UsbDevice>> listDevices() async => [];
}

class UsbDevice {
  String? get productName => null;
  String get deviceName => '';
  int get deviceId => 0;
  Future<UsbPort?> create() async => null;
}

class UsbPort {
  // Constants
  static const int DATABITS_8 = 8;
  static const int STOPBITS_1 = 1;
  static const int PARITY_NONE = 0;

  Future<bool> open() async {
    throw UnsupportedError('USB port operations not supported on web');
  }

  Future<void> setDTR(bool value) async {
    throw UnsupportedError('USB port operations not supported on web');
  }

  Future<void> setRTS(bool value) async {
    throw UnsupportedError('USB port operations not supported on web');
  }

  Future<void> setPortParameters(
    int baudRate,
    int dataBits,
    int stopBits,
    int parity,
  ) async {
    throw UnsupportedError('USB port operations not supported on web');
  }

  Future<void> write(Uint8List data) async {
    throw UnsupportedError('USB port operations not supported on web');
  }

  Future<void> close() async {}
}

class SerialPortConfig {
  int baudRate = 115200;
  int bits = 8;
  int stopBits = 1;
  SerialPortParity parity = SerialPortParity.none;
  SerialPortRts rts = SerialPortRts.on;
  SerialPortDtr dtr = SerialPortDtr.on;
}

class SerialPortParity {
  static const SerialPortParity none = SerialPortParity._(0);
  static const SerialPortParity even = SerialPortParity._(1);
  static const SerialPortParity odd = SerialPortParity._(2);

  final int value;
  const SerialPortParity._(this.value);
}

class SerialPortRts {
  static const SerialPortRts off = SerialPortRts._(0);
  static const SerialPortRts on = SerialPortRts._(1);

  final int value;
  const SerialPortRts._(this.value);
}

class SerialPortDtr {
  static const SerialPortDtr off = SerialPortDtr._(0);
  static const SerialPortDtr on = SerialPortDtr._(1);

  final int value;
  const SerialPortDtr._(this.value);
}

class SerialPortError {
  final String? message;
  SerialPortError(this.message);
}

class SerialPort {
  SerialPort(String port) {
    throw UnsupportedError('Serial port operations not supported on web');
  }

  static List<String> get availablePorts => [];

  SerialPortConfig? config;

  bool openReadWrite() {
    throw UnsupportedError('Serial port operations not supported on web');
  }

  static SerialPortError? get lastError => null;

  void write(Uint8List data) {
    throw UnsupportedError('Serial port operations not supported on web');
  }

  void close() {}
}

class SerialPortReader {
  SerialPortReader(SerialPort port) {
    throw UnsupportedError('Serial port reader not supported on web');
  }

  void close() {}
}


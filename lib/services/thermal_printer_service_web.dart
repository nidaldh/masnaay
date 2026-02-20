// Web-specific implementation for USB Serial using Web Serial API
// This file is imported conditionally for web platform

import 'dart:html' as html;
import 'dart:typed_data';
import 'dart:js' as js;

class WebSerialPort {
  dynamic _port;
  String? _portName;

  WebSerialPort(this._port, this._portName);

  String? get portName => _portName;
  dynamic get port => _port;
}

class ThermalPrinterServiceWeb {
  WebSerialPort? _webSerialPort;

  /// Get available serial ports on web using Web Serial API
  /// Note: Web Serial API requires user interaction to request ports
  Future<List<String>> getAvailableUSBPorts() async {
    // Web Serial API doesn't allow listing ports without user interaction
    // We return an empty list and will request port on connection
    return [];
  }

  /// Request and connect to a serial port on web
  Future<bool> connectUSB(String? portName) async {
    try {
      // Check if Web Serial API is available
      if (!_isWebSerialAvailable()) {
        throw Exception('Web Serial API is not supported in this browser. Please use Chrome, Edge, or Opera.');
      }

      // Request port access (requires user gesture)
      final port = await _requestSerialPort();
      if (port == null) {
        throw Exception('No port selected or permission denied');
      }

      // Open the port
      await _openPort(port, 115200);

      // Get port info for identification
      final portInfo = js.context.callMethod('getPortInfo', [port]);
      final name = portInfo != null ? portInfo['name'] : 'Serial Port';

      _webSerialPort = WebSerialPort(port, name);
      return true;
    } catch (e) {
      throw Exception('Failed to connect to web USB printer: $e');
    }
  }

  /// Check if Web Serial API is available
  bool _isWebSerialAvailable() {
    try {
      return js.context.hasProperty('navigator') &&
          js.context['navigator'].hasProperty('serial');
    } catch (e) {
      return false;
    }
  }

  /// Request serial port access (requires user gesture)
  Future<dynamic> _requestSerialPort() async {
    try {
      final navigator = js.context['navigator'];
      final serial = navigator['serial'];
      
      // Request port with filters for thermal printers
      // Common USB-to-Serial chip vendors: FTDI, CH340, CP210x, etc.
      final port = await serial.callMethod('requestPort', [
        js.JsObject.jsify({
          'filters': [
            {'usbVendorId': 0x0403}, // FTDI
            {'usbVendorId': 0x1a86}, // CH340
            {'usbVendorId': 0x10c4}, // Silicon Labs (CP210x)
            // Add more vendor IDs as needed for Rongta RP400H
          ]
        })
      ]);
      return port;
    } catch (e) {
      return null;
    }
  }

  /// Open serial port with configuration
  Future<void> _openPort(dynamic port, int baudRate) async {
    try {
      await port.callMethod('open', [
        js.JsObject.jsify({
          'baudRate': baudRate,
          'dataBits': 8,
          'stopBits': 1,
          'parity': 'none',
          'bufferSize': 255,
          'flowControl': 'none',
        })
      ]);
    } catch (e) {
      throw Exception('Failed to open serial port: $e');
    }
  }

  /// Write data to serial port
  Future<void> write(Uint8List data) async {
    if (_webSerialPort == null || _webSerialPort!.port == null) {
      throw Exception('Serial port not connected');
    }

    try {
      final writer = _webSerialPort!.port['writable'].callMethod('getWriter');
      await writer.callMethod('write', [data]);
      await writer.callMethod('releaseLock');
    } catch (e) {
      throw Exception('Failed to write to serial port: $e');
    }
  }

  /// Close serial port
  Future<void> close() async {
    if (_webSerialPort?.port != null) {
      try {
        await _webSerialPort!.port.callMethod('close');
      } catch (e) {
        // Ignore errors during cleanup
      }
      _webSerialPort = null;
    }
  }

  WebSerialPort? get currentPort => _webSerialPort;
}


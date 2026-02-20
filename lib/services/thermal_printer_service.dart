import 'dart:io' if (dart.library.html) 'platform_stub.dart' as io;
import 'dart:typed_data';
import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import 'thermal_printer_service_imports.dart';

enum PrinterConnectionType {
  usb,
  bluetooth,
  network,
}

class ThermalPrinterService {
  BluetoothConnection? _bluetoothConnection;
  io.Socket? _networkSocket;
  PrinterConnectionType? _currentConnectionType;

  // USB connection state
  dynamic _usbPort; // For Android (UsbPort) - only used when not web
  dynamic
      _serialPort; // For Windows/macOS (SerialPort) - only used when not web
  dynamic _serialPortReader; // For Windows/macOS - only used when not web
  dynamic _webSerialPort; // For Web (Web Serial API port)

  /// Get list of available USB serial ports/devices
  Future<List<String>> getAvailableUSBPorts() async {
    if (kIsWeb) {
      // Web: Use Web Serial API
      return await _getWebSerialPorts();
    } else if (!kIsWeb && io.Platform.isAndroid) {
      // Android: Use usb_serial package
      try {
        final devices = await UsbSerial.listDevices();
        return devices.map<String>((device) {
          // Use product name or device name as identifier
          final name = device.productName;
          if (name != null && name.isNotEmpty) {
            return name;
          }
          final deviceName = device.deviceName;
          if (deviceName.isNotEmpty) {
            return deviceName;
          }
          return 'USB Device ${device.deviceId}';
        }).toList();
      } catch (e) {
        return [];
      }
    } else if (!kIsWeb &&
        (io.Platform.isWindows || io.Platform.isMacOS || io.Platform.isLinux)) {
      // Desktop: Use flutter_libserialport
      try {
        final ports = SerialPort.availablePorts;
        return ports;
      } catch (e) {
        return [];
      }
    }
    return [];
  }

  /// Get available serial ports on web using Web Serial API
  Future<List<String>> _getWebSerialPorts() async {
    // Web Serial API doesn't allow listing ports without user interaction
    // We return a placeholder that will trigger port request on connection
    // The actual port selection happens in _connectUSBWeb
    return ['Select USB Device...'];
  }

  /// Connect to printer via USB
  Future<bool> connectUSB(String? port) async {
    try {
      // Disconnect existing connection if any
      await disconnect();

      if (kIsWeb) {
        return await _connectUSBWeb(port);
      } else if (io.Platform.isAndroid) {
        return await _connectUSBAndroid(port);
      } else if (io.Platform.isWindows ||
          io.Platform.isMacOS ||
          io.Platform.isLinux) {
        return await _connectUSBDesktop(port);
      } else {
        throw Exception('USB connection not supported on this platform');
      }
    } catch (e) {
      throw Exception('Failed to connect to USB printer: $e');
    }
  }

  /// Connect USB on Web using Web Serial API
  Future<bool> _connectUSBWeb(String? portName) async {
    try {
      // Check if Web Serial API is available
      if (kIsWeb) {
        // Use JavaScript interop to access Web Serial API
        // This requires the web/index.html to have the Web Serial API polyfill or native support
        const platform = MethodChannel('com.mahaly/web_serial');

        // Request port access (Web Serial API requires user gesture)
        // Pass filters for common USB-to-Serial chip vendors used in thermal printers
        final portInfo = await platform.invokeMethod('requestPort', {
          'filters': [
            {'usbVendorId': 0x0403}, // FTDI
            {'usbVendorId': 0x1a86}, // CH340
            {'usbVendorId': 0x10c4}, // Silicon Labs (CP210x)
            // Rongta RP400H may use different chips, so we'll try to match any serial device
          ]
        });

        if (portInfo == null) {
          throw Exception(
              'No port selected or permission denied. Please ensure you are using Chrome, Edge, or Opera browser.');
        }

        // Open the port with configuration
        final opened = await platform.invokeMethod('openPort', {
          'portInfo': portInfo,
          'baudRate': 115200, // Common baud rate for thermal printers
          'dataBits': 8,
          'stopBits': 1,
          'parity': 'none',
        });

        if (opened != true) {
          throw Exception('Failed to open serial port');
        }

        _webSerialPort = portInfo;
        _currentConnectionType = PrinterConnectionType.usb;
        return true;
      } else {
        throw Exception('Web Serial API only available on web platform');
      }
    } catch (e) {
      throw Exception(
          'Failed to connect to web USB printer: $e. Note: Web Serial API requires Chrome, Edge, or Opera browser and HTTPS connection.');
    }
  }

  /// Connect USB on Android
  Future<bool> _connectUSBAndroid(String? portName) async {
    try {
      // Request USB permissions
      // Note: USB permissions are typically handled by the usb_serial package

      List<UsbDevice> devices = await UsbSerial.listDevices();
      if (devices.isEmpty) {
        throw Exception('No USB devices found');
      }

      UsbDevice selectedDevice;
      if (portName != null && portName.isNotEmpty) {
        // Find device by name (product name or device name)
        try {
          selectedDevice = devices.firstWhere(
            (d) {
              final productName = d.productName;
              final deviceName = d.deviceName;
              return productName == portName || deviceName == portName;
            },
          );
        } catch (e) {
          // If not found, use first device
          selectedDevice = devices.first;
        }
      } else {
        // Use first available device
        selectedDevice = devices.first;
      }

      // Create port from device
      UsbPort? usbPort = await selectedDevice.create();
      if (usbPort == null) {
        throw Exception('Failed to create USB port');
      }

      // Open the port
      final openResult = await usbPort.open();
      if (openResult != true) {
        throw Exception('Failed to open USB port');
      }

      // Configure port settings (common for thermal printers)
      await usbPort.setDTR(true);
      await usbPort.setRTS(true);
      await usbPort.setPortParameters(
        115200, // Baud rate (common for thermal printers)
        UsbPort.DATABITS_8,
        UsbPort.STOPBITS_1,
        UsbPort.PARITY_NONE,
      );

      _usbPort = usbPort;
      _currentConnectionType = PrinterConnectionType.usb;
      return true;
    } catch (e) {
      throw Exception('Failed to connect to Android USB printer: $e');
    }
  }

  /// Connect USB on Desktop (Windows/macOS/Linux)
  Future<bool> _connectUSBDesktop(String? port) async {
    try {
      if (port == null || port.isEmpty) {
        // Get first available port if none specified
        final ports = SerialPort.availablePorts;
        if (ports.isEmpty) {
          throw Exception('No USB serial ports found');
        }
        port = ports.first;
      }

      // Open serial port
      _serialPort = SerialPort(port);

      // Configure port settings
      _serialPort!.config = SerialPortConfig()
        ..baudRate = 115200 // Common baud rate for thermal printers
        ..bits = 8
        ..stopBits = 1
        ..parity = SerialPortParity.none
        ..rts = SerialPortRts.on
        ..dtr = SerialPortDtr.on;

      // Open the port
      if (!_serialPort!.openReadWrite()) {
        final error = SerialPort.lastError;
        throw Exception(
            'Failed to open serial port: ${error?.message ?? "Unknown error"}');
      }

      // Create reader (though we mainly write)
      _serialPortReader = SerialPortReader(_serialPort!);

      _currentConnectionType = PrinterConnectionType.usb;
      return true;
    } catch (e) {
      if (_serialPort != null) {
        _serialPort!.close();
        _serialPort = null;
      }
      throw Exception('Failed to connect to desktop USB printer: $e');
    }
  }

  /// Connect to printer via Bluetooth
  Future<bool> connectBluetooth(String address) async {
    try {
      // Request Bluetooth permissions
      final bluetoothStatus = await Permission.bluetooth.request();
      if (!bluetoothStatus.isGranted) {
        throw Exception('Bluetooth permission not granted');
      }

      // Disconnect existing connection if any
      await disconnect();

      // Connect to Bluetooth device
      _bluetoothConnection = await BluetoothConnection.toAddress(address);
      if (_bluetoothConnection != null && _bluetoothConnection!.isConnected) {
        _currentConnectionType = PrinterConnectionType.bluetooth;
        return true;
      }
      return false;
    } catch (e) {
      throw Exception('Failed to connect to Bluetooth printer: $e');
    }
  }

  /// Connect to printer via Network
  Future<bool> connectNetwork(String ip, {int port = 9100}) async {
    try {
      // Disconnect existing connection if any
      await disconnect();

      // Connect to network printer via socket
      _networkSocket = await io.Socket.connect(ip, port,
          timeout: const Duration(seconds: 5));
      if (_networkSocket != null) {
        _currentConnectionType = PrinterConnectionType.network;
        return true;
      }
      return false;
    } catch (e) {
      throw Exception('Failed to connect to network printer: $e');
    }
  }

  /// Print barcode label with product name
  Future<void> printBarcodeLabel({
    required String barcode,
    required String productName,
    PrinterConnectionType? connectionType,
    String? bluetoothAddress,
    String? networkIP,
    int? networkPort,
    String? usbPort,
  }) async {
    try {
      // Connect if not already connected
      if (_currentConnectionType == null ||
          (connectionType != null &&
              _currentConnectionType != connectionType)) {
        bool connected = false;

        if (connectionType == PrinterConnectionType.bluetooth &&
            bluetoothAddress != null) {
          connected = await connectBluetooth(bluetoothAddress);
        } else if (connectionType == PrinterConnectionType.network &&
            networkIP != null) {
          connected =
              await connectNetwork(networkIP, port: networkPort ?? 9100);
        } else if (connectionType == PrinterConnectionType.usb) {
          // USB port should be provided, but if null, will use first available
          connected = await connectUSB(usbPort);
        }

        if (!connected) {
          throw Exception('Failed to connect to printer');
        }
      }

      // Generate ESC/POS commands
      final generator =
          Generator(PaperSize.mm58, await _getCapabilityProfile());
      final List<int> bytes = [];

      // Initialize printer
      bytes.addAll(generator.reset());
      bytes.addAll(generator.text(productName,
          styles: PosStyles(
            align: PosAlign.center,
            bold: true,
            height: PosTextSize.size2,
            width: PosTextSize.size2,
          )));
      bytes.addAll(generator.feed(1));

      // Print barcode
      // Detect barcode type
      final barcodeType = _detectBarcodeType(barcode);
      bytes.addAll(_printBarcode(generator, barcode, barcodeType));

      bytes.addAll(generator.feed(1));
      bytes.addAll(generator.text(barcode,
          styles: PosStyles(
            align: PosAlign.center,
            height: PosTextSize.size1,
            width: PosTextSize.size1,
          )));
      bytes.addAll(generator.feed(2));
      bytes.addAll(generator.cut());

      // Send to printer
      if (_currentConnectionType == PrinterConnectionType.bluetooth &&
          _bluetoothConnection != null &&
          _bluetoothConnection!.isConnected) {
        _bluetoothConnection!.output.add(Uint8List.fromList(bytes));
        await _bluetoothConnection!.output.allSent;
      } else if (_currentConnectionType == PrinterConnectionType.network &&
          _networkSocket != null) {
        _networkSocket!.add(bytes);
        await _networkSocket!.flush();
      } else if (_currentConnectionType == PrinterConnectionType.usb) {
        await _sendDataViaUSB(bytes);
      } else {
        throw Exception('Printer not connected');
      }
    } catch (e) {
      throw Exception('Failed to print barcode: $e');
    }
  }

  /// Detect barcode type for ESC/POS
  String _detectBarcodeType(String barcode) {
    final cleaned = barcode.trim();

    if (RegExp(r'^\d{13}$').hasMatch(cleaned)) {
      return 'EAN13';
    }
    if (RegExp(r'^\d{8}$').hasMatch(cleaned)) {
      return 'EAN8';
    }
    // Default to CODE128
    return 'CODE128';
  }

  /// Print barcode using ESC/POS commands
  List<int> _printBarcode(
    Generator generator,
    String barcode,
    String type,
  ) {
    // Convert barcode string to list of characters (as strings, not code units)
    final barcodeData = barcode.split('');

    switch (type) {
      case 'EAN13':
        return generator.barcode(
          Barcode.ean13(barcodeData),
          width: 2,
          height: 100,
          font: BarcodeFont.fontA,
        );
      case 'EAN8':
        return generator.barcode(
          Barcode.ean8(barcodeData),
          width: 2,
          height: 100,
          font: BarcodeFont.fontA,
        );
      case 'CODE128':
      default:
        return generator.barcode(
          Barcode.code128(barcodeData),
          width: 2,
          height: 100,
          font: BarcodeFont.fontA,
        );
    }
  }

  /// Get capability profile for printer
  Future<CapabilityProfile> _getCapabilityProfile() async {
    // Rongta RP400H typically uses ESC/POS standard profile
    return await CapabilityProfile.load();
  }

  /// Send data via USB connection
  Future<void> _sendDataViaUSB(List<int> bytes) async {
    if (kIsWeb && _webSerialPort != null) {
      // Web: Use Web Serial API via platform channel
      const platform = MethodChannel('com.mahaly/web_serial');
      await platform.invokeMethod('write', {
        'portInfo': _webSerialPort,
        'data': bytes,
      });
    } else if (!kIsWeb && io.Platform.isAndroid && _usbPort != null) {
      // Android: Use UsbPort
      await _usbPort!.write(Uint8List.fromList(bytes));
    } else if (!kIsWeb &&
        (io.Platform.isWindows || io.Platform.isMacOS || io.Platform.isLinux) &&
        _serialPort != null) {
      // Desktop: Use SerialPort
      _serialPort!.write(Uint8List.fromList(bytes));
    } else {
      throw Exception('USB port not connected');
    }
  }

  /// Disconnect from printer
  Future<void> disconnect() async {
    if (_bluetoothConnection != null) {
      await _bluetoothConnection!.finish();
      _bluetoothConnection = null;
    }
    if (_networkSocket != null) {
      await _networkSocket!.close();
      _networkSocket = null;
    }
    if (kIsWeb && _webSerialPort != null) {
      // Web: Close Web Serial port
      try {
        const platform = MethodChannel('com.mahaly/web_serial');
        await platform.invokeMethod('closePort', {'portInfo': _webSerialPort});
      } catch (e) {
        // Ignore errors during cleanup
      }
      _webSerialPort = null;
    } else if (!kIsWeb && _usbPort != null) {
      // Android USB port cleanup
      await _usbPort!.close();
      _usbPort = null;
    }
    if (!kIsWeb && _serialPort != null) {
      // Desktop serial port cleanup
      _serialPortReader?.close();
      _serialPortReader = null;
      _serialPort!.close();
      _serialPort = null;
    }
    _currentConnectionType = null;
  }
}

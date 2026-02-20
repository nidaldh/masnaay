import 'dart:typed_data';

/// Stub implementation for file saving on unsupported platforms.
Future<void> saveFile(Uint8List bytes, String fileName) async {
  // No-op or throw an error on unsupported platforms
  print('File saving is not supported on this platform.');
  // Or throw UnimplementedError('File saving not supported');
}

import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';

/// Saves the file to the temporary directory on non-web platforms.
/// Returns the File object representing the saved file.
Future<File> saveFile(Uint8List bytes, String fileName) async {
  // Ensure it returns Future<File>
  final sanitizedFileName = fileName.replaceAll(RegExp(r'[\\/*?:"<>|]'), '_');
  final outputDir = await getTemporaryDirectory();
  final filePath = '${outputDir.path}/$sanitizedFileName';
  final file = File(filePath);
  await file.writeAsBytes(bytes, flush: true);
  return file; // Make sure it returns the file
}

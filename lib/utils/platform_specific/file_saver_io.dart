import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';

/// Saves the file to the temporary directory on non-web platforms.
/// Returns the File object representing the saved file.
Future<File> saveFile(Uint8List bytes, String fileName) async {
  // Sanitize filename
  final sanitizedFileName = fileName.replaceAll(RegExp(r'[\\/*?:"<>|]'), '_');

  // Get the temporary directory
  final outputDir = await getTemporaryDirectory();

  // Create the file path
  final filePath = '${outputDir.path}/$sanitizedFileName';
  final file = File(filePath);

  // Write the bytes to the file
  await file.writeAsBytes(bytes, flush: true);

  // Return the file object
  return file;
}

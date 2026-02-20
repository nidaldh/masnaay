import 'dart:js_interop'; // Import for JS interop conversion
import 'dart:typed_data';
import 'package:web/web.dart' as web; // Use package:web

/// Saves the file using the browser's download functionality via package:web.
Future<void> saveFile(Uint8List bytes, String fileName) async {
  // Sanitize filename to remove characters not allowed in filenames
  final sanitizedFileName = fileName.replaceAll(RegExp(r'[\\/*?:"<>|]'), '_');

  // Convert Uint8List to JSUint8Array (which is a BlobPart)
  final jsUint8Array = bytes.toJS;

  // Create a JSArray containing the JSUint8Array for the Blob constructor
  final blobParts = [jsUint8Array].toJS;
  final blob = web.Blob(blobParts);

  // Create a download URL for the blob
  final url = web.URL.createObjectURL(blob);

  // Create an anchor element using web APIs
  final anchor = web.document.createElement('a') as web.HTMLAnchorElement
    ..href = url
    ..download = sanitizedFileName
    ..style.display = 'none';

  // Add the anchor to the DOM
  web.document.body?.append(anchor);

  // Trigger the download by clicking the anchor
  anchor.click();

  // Clean up by removing the anchor and revoking the URL
  anchor.remove();
  web.URL.revokeObjectURL(url);
}

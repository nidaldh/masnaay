export 'file_saver_stub.dart' // Default: Stub implementation
    if (dart.library.html) 'file_saver_web.dart' // Web implementation
    if (dart.library.io) 'file_saver_io.dart'; // IO implementation (Mobile, Desktop, etc.)

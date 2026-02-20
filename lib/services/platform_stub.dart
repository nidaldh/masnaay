// Platform stub for web - provides stubs for dart:io classes

// Stub for Socket (network connections not available on web)
class Socket {
  static Future<Socket> connect(String host, int port, {Duration? timeout}) {
    throw UnsupportedError('Network socket connections not supported on web');
  }
  
  Future<void> close() async {}
  void add(List<int> data) {}
  Future<void> flush() async {
    throw UnsupportedError('Network socket operations not supported on web');
  }
}

// Stub for Platform class
class Platform {
  static bool get isAndroid => false;
  static bool get isIOS => false;
  static bool get isWindows => false;
  static bool get isMacOS => false;
  static bool get isLinux => false;
}


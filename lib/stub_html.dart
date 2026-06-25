// Stub implementations for non-web platforms.
// These are only used when `dart:html` is unavailable.

class Blob {
  Blob(Object data, String type);
}

class Url {
  static String createObjectUrlFromBlob(Blob blob) => '';
  static void revokeObjectUrl(String url) {}
}

class AnchorElement {
  String? href;
  String? download;
  void click() {}
}

import 'dart:io' show ZLibEncoder;
import 'dart:typed_data';

/// Minimal PNG encoder for the store harness. Google Play wants 24-bit PNGs
/// (no alpha) for screenshots and the feature graphic, which
/// `ui.Image.toByteData(format: png)` can't produce.
Uint8List encodePng(
  Uint8List rgba,
  int width,
  int height, {
  bool alpha = false,
}) {
  final channels = alpha ? 4 : 3;
  final stride = width * channels + 1;
  final raw = Uint8List(stride * height);
  for (var y = 0; y < height; y++) {
    raw[y * stride] = 0; // filter: none
    for (var x = 0; x < width; x++) {
      final s = (y * width + x) * 4;
      final d = y * stride + 1 + x * channels;
      raw[d] = rgba[s];
      raw[d + 1] = rgba[s + 1];
      raw[d + 2] = rgba[s + 2];
      if (alpha) raw[d + 3] = rgba[s + 3];
    }
  }
  final out = BytesBuilder()
    ..add(const [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
  void chunk(String type, List<int> data) {
    final typed = [...type.codeUnits, ...data];
    out
      ..add(_u32(data.length))
      ..add(typed)
      ..add(_u32(_crc32(typed)));
  }

  chunk('IHDR', [
    ..._u32(width),
    ..._u32(height),
    8, // bit depth
    if (alpha) 6 else 2, // colour type: RGBA / RGB
    0,
    0,
    0,
  ]);
  chunk('IDAT', ZLibEncoder(level: 9).convert(raw));
  chunk('IEND', const []);
  return out.toBytes();
}

List<int> _u32(int v) => [
  (v >> 24) & 0xFF,
  (v >> 16) & 0xFF,
  (v >> 8) & 0xFF,
  v & 0xFF,
];

final _table = List<int>.generate(256, (n) {
  var c = n;
  for (var k = 0; k < 8; k++) {
    c = (c & 1) != 0 ? 0xEDB88320 ^ (c >> 1) : c >> 1;
  }
  return c;
});

int _crc32(List<int> bytes) {
  var c = 0xFFFFFFFF;
  for (final b in bytes) {
    c = _table[(c ^ b) & 0xFF] ^ (c >> 8);
  }
  return c ^ 0xFFFFFFFF;
}

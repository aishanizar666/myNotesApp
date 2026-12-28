import 'dart:typed_data';

class NoteImage {
  static const maxBytes = 5 * 1024 * 1024;
  final Uint8List bytes;
  final String format;
  NoteImage._(this.bytes, this.format);

  factory NoteImage(Uint8List bytes) {
    if (bytes.length > maxBytes) {
      throw const FormatException('Choose an image up to 5 MB.');
    }
    if (bytes.length >= 12) {
      if (bytes[0] == 255 && bytes[1] == 216 && bytes[2] == 255) {
        return NoteImage._(bytes, 'jpeg');
      }
      if (bytes[0] == 137 && String.fromCharCodes(bytes, 1, 4) == 'PNG') {
        return NoteImage._(bytes, 'png');
      }
      if (String.fromCharCodes(bytes, 0, 4) == 'RIFF' &&
          String.fromCharCodes(bytes, 8, 12) == 'WEBP') {
        return NoteImage._(bytes, 'webp');
      }
    }
    throw const FormatException('Choose a JPEG, PNG or WebP image.');
  }
}

/// "812 MB", "1.2 GB" (decimal units, as phone plans count them).
String dataSize(int bytes) {
  if (bytes >= 1e9) {
    final gb = bytes / 1e9;
    return '${gb >= 10 ? gb.round() : gb.toStringAsFixed(1)} GB';
  }
  return '${(bytes / 1e6).round()} MB';
}

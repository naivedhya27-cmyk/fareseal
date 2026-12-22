import 'package:qr/qr.dart';

/// Draws [text] as a QR code in SVG, with the quiet zone scanners need.
String qrSvg(String text) {
  final code = QrImage(
    QrCode.fromData(data: text, errorCorrectLevel: QrErrorCorrectLevel.M),
  );
  const quiet = 4;
  final size = code.moduleCount + 2 * quiet;
  final path = StringBuffer();
  for (var row = 0; row < code.moduleCount; row++) {
    var col = 0;
    while (col < code.moduleCount) {
      if (!code.isDark(row, col)) {
        col++;
        continue;
      }
      final from = col;
      while (col < code.moduleCount && code.isDark(row, col)) {
        col++;
      }
      path.write(
        'M${from + quiet} ${row + quiet}h${col - from}v1h${from - col}z',
      );
    }
  }
  return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 $size $size" '
      'shape-rendering="crispEdges"><path fill="#fff" d="M0 0h$size v$size H0z"/>'
      '<path fill="#111" d="$path"/></svg>';
}

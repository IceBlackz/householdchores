import 'package:material_ui/material_ui.dart';
import 'package:qr/qr.dart';

/// Draws [data] as a QR code. Always dark on white, because many cameras do not
/// read inverted codes.
class QrCodeView extends StatelessWidget {
  const QrCodeView({super.key, required this.data, this.size = 200});

  final String data;
  final double size;

  @override
  Widget build(BuildContext context) {
    final code = QrImage(QrCode(payload: QrPayload.fromString(data)));
    return Semantics(
      image: true,
      label: data,
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.all(16),
        child: CustomPaint(size: Size.square(size), painter: _QrPainter(code)),
      ),
    );
  }
}

class _QrPainter extends CustomPainter {
  const _QrPainter(this.code);
  final QrImage code;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black
      ..isAntiAlias = false;
    final module = size.width / code.moduleCount;
    for (var row = 0; row < code.moduleCount; row++) {
      for (var col = 0; col < code.moduleCount; col++) {
        if (!code.isDark(row, col)) continue;
        canvas.drawRect(
          Rect.fromLTWH(col * module, row * module, module, module),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_QrPainter oldDelegate) => oldDelegate.code != code;
}

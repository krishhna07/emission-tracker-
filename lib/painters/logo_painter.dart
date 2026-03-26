import 'package:flutter/material.dart';
import 'dart:math' as math;

class LogoPainter extends CustomPainter {
  final double progress;
  LogoPainter({this.progress = 1.0});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.4;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    // Draw Outer Circle
    paint.color = Colors.white.withOpacity(0.2 * progress);
    canvas.drawCircle(center, radius, paint);

    // Draw Leaf Shape
    final leafPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.greenAccent.withOpacity(0.8 * progress);

    final path = Path();
    path.moveTo(center.dx, center.dy - radius * 0.5);
    path.quadraticBezierTo(
      center.dx + radius * 0.5, center.dy - radius * 0.5,
      center.dx + radius * 0.5, center.dy,
    );
    path.quadraticBezierTo(
      center.dx + radius * 0.5, center.dy + radius * 0.5,
      center.dx, center.dy + radius * 0.5,
    );
    path.quadraticBezierTo(
      center.dx - radius * 0.5, center.dy + radius * 0.5,
      center.dx - radius * 0.5, center.dy,
    );
    path.quadraticBezierTo(
      center.dx - radius * 0.5, center.dy - radius * 0.5,
      center.dx, center.dy - radius * 0.5,
    );
    path.close();

    // Rotate and scale based on progress
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(progress * math.pi * 0.2);
    canvas.scale(progress);
    canvas.translate(-center.dx, -center.dy);
    canvas.drawPath(path, leafPaint);
    canvas.restore();

    // Draw 'E' in the middle
    const textPainter = TextSpan(
      text: 'E',
      style: TextStyle(
        color: Colors.black,
        fontSize: 40,
        fontWeight: FontWeight.w900,
      ),
    );
    final tp = TextPainter(
      text: textPainter,
      textDirection: TextDirection.ltr,
    );
    tp.layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant LogoPainter oldDelegate) => oldDelegate.progress != progress;
}

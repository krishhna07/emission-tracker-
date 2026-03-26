import 'dart:math' as math;
import 'package:flutter/material.dart';

class VehiclePainter extends CustomPainter {
  final String type;
  VehiclePainter({required this.type});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black87
      ..style = PaintingStyle.fill;

    if (type == "Car") {
      // Body
      final body = Path()
        ..moveTo(0, size.height * 0.7)
        ..lineTo(size.width * 0.05, size.height * 0.7)
        ..quadraticBezierTo(size.width * 0.1, size.height * 0.45, size.width * 0.25, size.height * 0.45)
        ..lineTo(size.width * 0.35, size.height * 0.15)
        ..lineTo(size.width * 0.65, size.height * 0.15)
        ..lineTo(size.width * 0.8, size.height * 0.45)
        ..lineTo(size.width * 0.95, size.height * 0.5)
        ..lineTo(size.width, size.height * 0.7)
        ..lineTo(size.width, size.height * 0.85)
        ..lineTo(0, size.height * 0.85)
        ..close();
      canvas.drawPath(body, paint);
      
      // Wheels
      paint.color = Colors.black;
      canvas.drawCircle(Offset(size.width * 0.2, size.height * 0.85), 11, paint);
      canvas.drawCircle(Offset(size.width * 0.8, size.height * 0.85), 11, paint);
      
      // Window detail
      paint.color = Colors.white;
      final window = Path()
        ..moveTo(size.width * 0.38, size.height * 0.2)
        ..lineTo(size.width * 0.62, size.height * 0.2)
        ..lineTo(size.width * 0.75, size.height * 0.45)
        ..lineTo(size.width * 0.3, size.height * 0.45)
        ..close();
      canvas.drawPath(window, paint);

    } else if (type == "Bus") {
      // Body
      final body = Path()
        ..addRRect(RRect.fromLTRBR(0, size.height * 0.05, size.width, size.height * 0.85, const Radius.circular(6)));
      canvas.drawPath(body, paint);

      // Windows
      paint.color = Colors.white;
      for (int i = 0; i < 4; i++) {
        canvas.drawRRect(
          RRect.fromLTRBR(
            size.width * (0.08 + i * 0.22),
            size.height * 0.15,
            size.width * (0.24 + i * 0.22),
            size.height * 0.45,
            const Radius.circular(2),
          ),
          paint,
        );
      }

      // Wheels
      paint.color = Colors.black;
      canvas.drawCircle(Offset(size.width * 0.2, size.height * 0.85), 13, paint);
      canvas.drawCircle(Offset(size.width * 0.8, size.height * 0.85), 13, paint);

    } else if (type == "Bike") {
      final body = Path()
        ..moveTo(size.width * 0.2, size.height * 0.85)
        ..lineTo(size.width * 0.4, size.height * 0.5)
        ..lineTo(size.width * 0.6, size.height * 0.5)
        ..lineTo(size.width * 0.8, size.height * 0.3)
        ..lineTo(size.width * 0.8, size.height * 0.85)
        ..close();
      canvas.drawPath(body, paint);
      canvas.drawCircle(Offset(size.width * 0.2, size.height * 0.85), 12, paint);
      canvas.drawCircle(Offset(size.width * 0.8, size.height * 0.85), 12, paint);

    } else if (type == "Truck") {
      canvas.drawRRect(RRect.fromLTRBR(size.width * 0.7, size.height * 0.3, size.width, size.height * 0.85, const Radius.circular(4)), paint);
      canvas.drawRRect(RRect.fromLTRBR(0, size.height * 0.1, size.width * 0.68, size.height * 0.85, const Radius.circular(4)), paint);
      canvas.drawCircle(Offset(size.width * 0.15, size.height * 0.85), 12, paint);
      canvas.drawCircle(Offset(size.width * 0.45, size.height * 0.85), 12, paint);
      canvas.drawCircle(Offset(size.width * 0.85, size.height * 0.85), 12, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class RealisticSmokePainter extends CustomPainter {
  final double progress;
  final double emission;
  final bool isDark;
  RealisticSmokePainter(this.progress, this.emission, {this.isDark = false});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    int particles = (emission * 1.5).toInt().clamp(5, 40);
    Color smokeBaseColor = emission > 30 ? const Color(0xFF333333) : Colors.black26;

    for (int i = 0; i < particles; i++) {
      double t = (progress + (i / particles)) % 1.0;
      double hOffset = math.sin(progress * 2 * math.pi) * 15;
      double startX = size.width / 2 - 25 + hOffset;
      double startY = size.height / 2 + 10;
      double x = startX - (t * 200);
      double y = startY - (t * 40) + (math.sin(t * 12 + i) * 15);
      double radius = 4 + (t * 30);
      double opacity = (0.5 * (1.0 - t)).clamp(0.0, 1.0);
      paint.color = smokeBaseColor.withOpacity(opacity * (emission / 50).clamp(0.3, 1.0));
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }
  @override
  bool shouldRepaint(RealisticSmokePainter oldDelegate) => true;
}

class InfiniteRoadPainter extends CustomPainter {
  final double progress;
  final bool isDark;
  InfiniteRoadPainter(this.progress, {this.isDark = false});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black12
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    double dashWidth = 20; double dashSpace = 30;
    double startX = - (progress * (dashWidth + dashSpace));
    while (startX < size.width) {
      canvas.drawLine(Offset(startX, 0), Offset(startX + dashWidth, 0), paint);
      startX += dashWidth + dashSpace;
    }
  }
  @override
  bool shouldRepaint(InfiniteRoadPainter oldDelegate) => true;
}

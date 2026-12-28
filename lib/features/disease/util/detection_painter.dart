import 'package:flutter/material.dart';

class DetectionPainter extends CustomPainter {
  final List<Map<String, dynamic>> detections;
  final double imageWidth;
  final double imageHeight;

  DetectionPainter({
    required this.detections,
    required this.imageWidth,
    required this.imageHeight,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (imageWidth <= 0 ||
        imageHeight <= 0 ||
        size.isEmpty) {
      return;
    }

    // Match BoxFit.contain used by Image.memory.
    final widthScale = size.width / imageWidth;
    final heightScale = size.height / imageHeight;

    final scale = widthScale < heightScale
        ? widthScale
        : heightScale;

    final displayedWidth = imageWidth * scale;
    final displayedHeight = imageHeight * scale;

    final offsetX = (size.width - displayedWidth) / 2;
    final offsetY = (size.height - displayedHeight) / 2;

    final boxPaint = Paint()
      ..color = const Color(0xFF10C878)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    final labelPaint = Paint()
      ..color = const Color(0xFF087A59);

    for (final detection in detections) {
      final rawBox = detection['bounding_box'];

      if (rawBox is! Map) continue;

      final box = Map<String, dynamic>.from(rawBox);

      final x1 = box['x1'];
      final y1 = box['y1'];
      final x2 = box['x2'];
      final y2 = box['y2'];

      if (x1 is! num ||
          y1 is! num ||
          x2 is! num ||
          y2 is! num) {
        continue;
      }

      final left = offsetX + x1.toDouble() * scale;
      final top = offsetY + y1.toDouble() * scale;
      final right = offsetX + x2.toDouble() * scale;
      final bottom = offsetY + y2.toDouble() * scale;

      final rect = Rect.fromLTRB(
        left.clamp(0.0, size.width),
        top.clamp(0.0, size.height),
        right.clamp(0.0, size.width),
        bottom.clamp(0.0, size.height),
      );

      if (rect.width <= 0 || rect.height <= 0) continue;

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          rect,
          const Radius.circular(5),
        ),
        boxPaint,
      );

      final className =
          detection['class_name']?.toString() ?? 'Unknown';

      final confidence =
          (detection['confidence'] as num?)?.toDouble() ?? 0;

      final label =
          '$className ${(confidence * 100).toStringAsFixed(1)}%';

      final textPainter = TextPainter(
        text: TextSpan(
          text: label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: size.width - 10);

      final labelWidth = textPainter.width + 10;
      final labelHeight = textPainter.height + 6;

      final labelTop = (rect.top - labelHeight)
          .clamp(0.0, size.height - labelHeight);

      final labelLeft = rect.left
          .clamp(0.0, size.width - labelWidth);

      final labelRect = Rect.fromLTWH(
        labelLeft,
        labelTop,
        labelWidth,
        labelHeight,
      );

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          labelRect,
          const Radius.circular(4),
        ),
        labelPaint,
      );

      textPainter.paint(
        canvas,
        Offset(labelRect.left + 5, labelRect.top + 3),
      );
    }
  }

  @override
  bool shouldRepaint(covariant DetectionPainter oldDelegate) {
    return oldDelegate.detections != detections ||
        oldDelegate.imageWidth != imageWidth ||
        oldDelegate.imageHeight != imageHeight;
  }
}

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/constants/app_constants.dart';
import '../../services/plant_disease_api.dart';

class DiseasePage extends StatefulWidget {
  const DiseasePage({super.key});

  @override
  State<DiseasePage> createState() => _DiseasePageState();
}

class _DiseasePageState extends State<DiseasePage> {
  final ImagePicker _picker = ImagePicker();
  final PlantDiseaseApi _api = PlantDiseaseApi();

  Uint8List? _imageBytes;
  String? _fileName;

  Map<String, dynamic>? _prediction;

  bool _busy = false;
  String? _error;

  Future<void> _pick(ImageSource source) async {
    try {
      final result = await _picker.pickImage(
        source: source,
        imageQuality: 88,
        maxWidth: 1600,
      );

      if (result == null) return;

      final bytes = await result.readAsBytes();

      if (!mounted) return;

      setState(() {
        _imageBytes = bytes;
        _fileName = result.name;
        _prediction = null;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not select image: $e'),
        ),
      );
    }
  }

  Future<void> _analyze() async {
    if (_imageBytes == null || _fileName == null || _busy) {
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
      _prediction = null;
    });

    try {
      final result = await _api.predict(
        imageBytes: _imageBytes!,
        fileName: _fileName!,
      );

      if (!mounted) return;

      setState(() {
        _prediction = result;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  void _clearImage() {
    setState(() {
      _imageBytes = null;
      _fileName = null;
      _prediction = null;
      _error = null;
      _busy = false;
    });
  }

  List<Map<String, dynamic>> get _detections {
    final raw = _prediction?['detections'];

    if (raw is! List) return [];

    return raw
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  Map<String, dynamic>? get _imageSize {
    final raw = _prediction?['image_size'];

    if (raw is! Map) return null;

    return Map<String, dynamic>.from(raw);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 24, 22, 30),
        children: [
          const Text(
            'Disease Detection',
            style: TextStyle(
              fontSize: 31,
              fontWeight: FontWeight.bold,
              color: AppConstants.ink,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Upload a plant leaf image to detect possible diseases.',
            style: TextStyle(
              fontSize: 14,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 24),
          _buildImagePreview(),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _ImageAction(
                icon: Icons.add_a_photo_outlined,
                label: 'Camera',
                onTap: _busy ? null : () => _pick(ImageSource.camera),
              ),
              _ImageAction(
                icon: Icons.image_outlined,
                label: 'Gallery',
                onTap: _busy ? null : () => _pick(ImageSource.gallery),
              ),
              _ImageAction(
                icon: Icons.hide_image_outlined,
                label: 'Clear',
                onTap: _busy || _imageBytes == null ? null : _clearImage,
              ),
            ],
          ),
          const SizedBox(height: 26),
          _buildAnalyzeButton(),
          if (_error != null) ...[
            const SizedBox(height: 18),
            _buildError(),
          ],
          if (_prediction != null) ...[
            const SizedBox(height: 24),
            _buildResults(),
          ],
        ],
      ),
    );
  }

  Widget _buildImagePreview() {
    return Container(
        height: 330,
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(26),
        ),
        child: _imageBytes == null
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_photo_alternate_outlined,
                      size: 58,
                      color: Colors.black38,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'No image selected',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              )
            : Stack(
                alignment: Alignment.center,
                children: [
                  Image.memory(
                    _imageBytes!,
                    fit: BoxFit.contain,
                    width: double.infinity,
                  ),
                  if (_prediction != null && _imageSize != null)
                    Positioned.fill(
                      child: CustomPaint(
                        painter: DetectionPainter(
                          detections: _detections, // _prediction!['detections']
                          imageWidth: _imageSize!['width'].toDouble(),
                          imageHeight: _imageSize!['height'].toDouble(),
                        ),
                      ),
                    ),
                ],
              ));
  }

  Widget _buildAnalyzeButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: FilledButton.icon(
        onPressed: _imageBytes == null || _busy ? null : _analyze,
        style: FilledButton.styleFrom(
          backgroundColor: AppConstants.brandGreen,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        icon: _busy
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.auto_awesome),
        label: Text(
          _busy ? 'Analyzing image...' : 'Analyze image',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildError() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.red.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, color: Colors.red),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _error!,
              style: const TextStyle(
                color: Colors.red,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResults() {
    final count = (_prediction?['count'] as num?)?.toInt() ?? 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFE8F77B),
            Color(0xFF6CE7A2),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Expanded(
                child: Text(
                  'DETECTION RESULTS',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.ink,
                  ),
                ),
              ),
              Icon(
                Icons.verified_outlined,
                size: 30,
                color: AppConstants.ink,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            count == 0
                ? 'No objects detected in this image.'
                : '$count detection(s) found.',
            style: const TextStyle(
              fontSize: 15,
              color: AppConstants.ink,
            ),
          ),
          if (count > 0) ...[
            const SizedBox(height: 16),
            ..._detections.map(_buildDetectionCard),
          ],
          const SizedBox(height: 10),
          const Text(
            'Results are model predictions and should be verified before making treatment decisions.',
            style: TextStyle(
              fontSize: 12,
              color: AppConstants.ink,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetectionCard(Map<String, dynamic> detection) {
    final className = detection['class_name']?.toString() ?? 'Unknown';

    final classId = (detection['class_id'] as num?)?.toInt() ?? -1;

    final confidence = (detection['confidence'] as num?)?.toDouble() ?? 0;

    final percentage = (confidence * 100).toStringAsFixed(1);

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.eco_outlined,
            color: AppConstants.ink,
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  className,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.ink,
                  ),
                ),
                Text(
                  'Class ID: $classId',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '$percentage%',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppConstants.ink,
            ),
          ),
        ],
      ),
    );
  }
}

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
    if (imageWidth <= 0 || imageHeight <= 0) return;

    // Match BoxFit.contain used by Image.memory.
    final widthScale = size.width / imageWidth;
    final heightScale = size.height / imageHeight;

    final double scale = widthScale < heightScale ? widthScale : heightScale;
    final displayedWidth = imageWidth * scale;
    final displayedHeight = imageHeight * scale;

    final offsetX = (size.width - displayedWidth) / 2;
    final offsetY = (size.height - displayedHeight) / 2;

    final boxPaint = Paint()
      ..color = const Color(0xFF10C878)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    final labelPaint = Paint()..color = const Color(0xFF10C878);

    for (final detection in detections) {
      final rawBox = detection['bounding_box'];

      if (rawBox is! Map) continue;

      final box = Map<String, dynamic>.from(rawBox);

      final x1 = (box['x1'] as num).toDouble();
      final y1 = (box['y1'] as num).toDouble();
      final x2 = (box['x2'] as num).toDouble();
      final y2 = (box['y2'] as num).toDouble();

      final rect = Rect.fromLTRB(
        offsetX + x1 * scale,
        offsetY + y1 * scale,
        offsetX + x2 * scale,
        offsetY + y2 * scale,
      );

      canvas.drawRect(rect, boxPaint);

      final className = detection['class_name']?.toString() ?? 'Unknown';

      final confidence = (detection['confidence'] as num?)?.toDouble() ?? 0;

      final label = '$className ${(confidence * 100).toStringAsFixed(1)}%';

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
      )..layout(maxWidth: size.width);

      final labelRect = Rect.fromLTWH(
        rect.left,
        (rect.top - textPainter.height - 6).clamp(
          0.0,
          size.height,
        ),
        textPainter.width + 10,
        textPainter.height + 6,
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

class _ImageAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _ImageAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Material(
          color: Colors.white,
          shape: const CircleBorder(),
          child: IconButton(
            onPressed: onTap,
            icon: Icon(icon, size: 29),
            padding: const EdgeInsets.all(18),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppConstants.ink,
          ),
        ),
      ],
    );
  }
}

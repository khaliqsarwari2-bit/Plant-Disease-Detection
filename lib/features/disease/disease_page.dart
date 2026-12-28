
import 'dart:typed_data';

import 'package:farmer/features/disease/util/detection_painter.dart';
import 'package:farmer/features/disease/util/image_action.dart';
import 'package:farmer/features/disease/util/result_badge.dart';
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
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _analyze() async {
    if (_imageBytes == null || _fileName == null || _busy) return;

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

  int get _detectionCount {
    final count = _prediction?['count'];

    if (count is num) return count.toInt();

    return _detections.length;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
        children: [
          _buildHeader(),
          const SizedBox(height: 24),
          _buildImagePreview(),
          const SizedBox(height: 16),
          _buildImageActions(),
          const SizedBox(height: 24),
          _buildAnalyzeButton(),
          if (_busy) ...[
            const SizedBox(height: 16),
            _buildLoadingInfo(),
          ],
          if (_error != null) ...[
            const SizedBox(height: 20),
            _buildError(),
          ],
          if (_prediction != null) ...[
            const SizedBox(height: 24),
            _buildResults(),
          ],
          const SizedBox(height: 24),
          _buildInformationCard(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                color: AppConstants.brandGreen.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Icon(
                Icons.biotech_rounded,
                color: AppConstants.brandGreen,
                size: 27,
              ),
            ),
            const SizedBox(width: 13),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Plant Health',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.black54,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Disease Detection',
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                      color: AppConstants.ink,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Text(
          'Identify possible plant diseases using AI. '
          'Upload a clear image of a plant leaf to get started.',
          style: TextStyle(
            fontSize: 14,
            height: 1.6,
            color: Colors.black54,
          ),
        ),
      ],
    );
  }

  Widget _buildImagePreview() {
    final imageSize = _imageSize;

    final width = imageSize?['width'];
    final height = imageSize?['height'];

    final canDrawBoxes = _prediction != null &&
        width is num &&
        height is num &&
        width > 0 &&
        height > 0;

    return Container(
      height: 320,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppConstants.brandGreen.withValues(alpha: 0.12),
        ),
      ),
      child: _imageBytes == null
          ? _buildEmptyPreview()
          : Stack(
              fit: StackFit.expand,
              children: [
                Image.memory(
                  _imageBytes!,
                  fit: BoxFit.contain,
                ),
                if (canDrawBoxes)
                  CustomPaint(
                    painter: DetectionPainter(
                      detections: _detections,
                      imageWidth: width.toDouble(),
                      imageHeight: height.toDouble(),
                    ),
                  ),
                Positioned(
                  left: 12,
                  bottom: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      _fileName ?? 'Selected image',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildEmptyPreview() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          height: 76,
          width: 76,
          decoration: BoxDecoration(
            color: AppConstants.brandGreen.withValues(alpha: 0.09),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.add_photo_alternate_outlined,
            size: 38,
            color: AppConstants.brandGreen,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'No image selected',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: AppConstants.ink,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Choose an image to analyze',
          style: TextStyle(
            fontSize: 13,
            color: Colors.black45,
          ),
        ),
      ],
    );
  }

  Widget _buildImageActions() {
    return Row(
      children: [
        Expanded(
          child: ImageAction(
            icon: Icons.camera_alt_outlined,
            label: 'Camera',
            onTap: _busy ? null : () => _pick(ImageSource.camera),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ImageAction(
            icon: Icons.photo_library_outlined,
            label: 'Gallery',
            onTap: _busy ? null : () => _pick(ImageSource.gallery),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ImageAction(
            icon: Icons.delete_outline_rounded,
            label: 'Clear',
            onTap: _busy || _imageBytes == null ? null : _clearImage,
          ),
        ),
      ],
    );
  }

  Widget _buildAnalyzeButton() {
    return SizedBox(
      height: 56,
      child: FilledButton.icon(
        onPressed: _imageBytes == null || _busy ? null : _analyze,
        style: FilledButton.styleFrom(
          backgroundColor: AppConstants.brandGreen,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.grey.shade300,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        icon: _busy
            ? const SizedBox(
                height: 19,
                width: 19,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.auto_awesome_rounded),
        label: Text(
          _busy ? 'Analyzing image...' : 'Analyze with AI',
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingInfo() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppConstants.brandGreen.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.hourglass_top_rounded,
            color: AppConstants.brandGreen,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'AI is examining your plant image. Please wait...',
              style: TextStyle(
                fontSize: 13,
                color: AppConstants.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.red.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: Colors.red,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _error!,
              style: const TextStyle(
                color: Colors.red,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResults() {
    final count = _detectionCount;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppConstants.brandGreen.withValues(alpha: 0.18),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 42,
                width: 42,
                decoration: BoxDecoration(
                  color: AppConstants.brandGreen.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.analytics_outlined,
                  color: AppConstants.brandGreen,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Analysis Results',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.ink,
                  ),
                ),
              ),
              ResultBadge(count: count),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            count == 0
                ? 'No objects were detected in this image.'
                : '$count detection(s) found in your image.',
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black54,
            ),
          ),
          if (count > 0 && _detections.isNotEmpty) ...[
            const SizedBox(height: 14),
            ..._detections.map(_buildDetectionCard),
          ],
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 12),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline,
                size: 17,
                color: Colors.black45,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'AI predictions are not a definitive diagnosis. '
                  'Verify results before choosing a treatment.',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: Colors.black54,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetectionCard(Map<String, dynamic> detection) {
    final className =
        detection['class_name']?.toString() ?? 'Unknown';

    final classId =
        (detection['class_id'] as num?)?.toInt() ?? -1;

    final confidence =
        (detection['confidence'] as num?)?.toDouble() ?? 0;

    final percentage =
        (confidence * 100).clamp(0, 100).toDouble();

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F8F5),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.eco_outlined,
                color: AppConstants.brandGreen,
                size: 24,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      className,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppConstants.ink,
                      ),
                    ),
                    Text(
                      'Class ID: $classId',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.black45,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${percentage.toStringAsFixed(1)}%',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppConstants.brandGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: percentage / 100,
              minHeight: 6,
              backgroundColor: Colors.black12,
              color: AppConstants.brandGreen,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Model confidence',
            style: TextStyle(
              fontSize: 11,
              color: Colors.black45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInformationCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F6F1),
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.tips_and_updates_outlined,
            color: AppConstants.brandGreen,
            size: 25,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tips for better results',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.ink,
                  ),
                ),
                SizedBox(height: 7),
                Text(
                  '• Use a clear, well-lit image.\n'
                  '• Focus on the affected leaf.\n'
                  '• Avoid blurry or distant images.\n'
                  '• Keep the leaf visible in the frame.',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.7,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

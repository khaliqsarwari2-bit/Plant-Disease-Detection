import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../core/config/app_config.dart';

class PlantDiseaseApi {
  Future<Map<String, dynamic>> predict({
    required Uint8List imageBytes,
    required String fileName,
  }) async {
    final baseUrl = AppConfig.plantDiseaseApiBaseUrl.trim();

    if (baseUrl.isEmpty) {
      throw Exception('Plant disease API URL is not configured.');
    }

    final normalizedBaseUrl = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;

    final uri = Uri.parse('$normalizedBaseUrl/api/v1/predict');

    final request = http.MultipartRequest('POST', uri);

    request.headers['Accept'] = 'application/json';

    // Determine image MIME type.
    final extension = fileName.split('.').last.toLowerCase();

    final MediaType contentType;

    switch (extension) {
      case 'jpg':
      case 'jpeg':
        contentType = MediaType('image', 'jpeg');
        break;

      case 'png':
        contentType = MediaType('image', 'png');
        break;

      case 'webp':
        contentType = MediaType('image', 'webp');
        break;

      default:
        throw Exception('Unsupported image format: $extension');
    }

    // Attach image to multipart request.
    request.files.add(
      http.MultipartFile.fromBytes(
        'image',
        imageBytes,
        filename: fileName,
        contentType: contentType,
      ),
    );

    // Send request.
    final streamedResponse = await request.send().timeout(
          const Duration(seconds: 180),
        );

    final response = await http.Response.fromStream(
      streamedResponse,
    ).timeout(const Duration(seconds: 30));

    Map<String, dynamic> data;

    try {
      final decoded = jsonDecode(response.body);

      if (decoded is! Map) {
        throw const FormatException('Invalid API response format.');
      }

      data = Map<String, dynamic>.from(decoded);
    } on FormatException {
      throw Exception(
        'The API returned an invalid response. '
        'Check that the FastAPI server is running.',
      );
    }

    if (response.statusCode != 200) {
      final detail = data['detail'] ?? 'Prediction failed.';
      throw Exception(detail.toString());
    }

    return data;
  }
}

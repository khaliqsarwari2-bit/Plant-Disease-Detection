import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/config/app_config.dart';
import '../domain/news_article.dart';

class NewsRepository {
  final http.Client _client;
  final String baseUrl;

  NewsRepository({
    http.Client? client,
    String? baseUrl,
  })  : _client = client ?? http.Client(),
        baseUrl = baseUrl ?? AppConfig.plantDiseaseApiBaseUrl;

  Future<List<NewsArticle>> getNews({
    String query = 'agriculture OR farming',
  }) async {
    final normalizedBaseUrl = baseUrl.endsWith('/')
        ? baseUrl
        : '$baseUrl/';

    final uri = Uri.parse(
      '${normalizedBaseUrl}api/v1/news/',
    ).replace(
      queryParameters: {'q': query},
    );

    final response = await _client
        .get(
          uri,
          headers: {'Accept': 'application/json'},
        )
        .timeout(const Duration(seconds: 25));

    if (response.statusCode != 200) {
      throw Exception(
        'Unable to load news (${response.statusCode}).',
      );
    }

    final data = jsonDecode(response.body);

    if (data is! Map<String, dynamic>) {
      throw const FormatException('Invalid news response.');
    }

    final articles = data['articles'];

    if (articles is! List) {
      throw const FormatException('Invalid articles data.');
    }

    return articles
        .whereType<Map<String, dynamic>>()
        .map(NewsArticle.fromJson)
        .toList();
  }

  void dispose() {
    _client.close();
  }
}

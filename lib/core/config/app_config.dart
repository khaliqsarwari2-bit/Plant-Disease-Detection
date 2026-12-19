import 'package:flutter_dotenv/flutter_dotenv.dart';

abstract final class AppConfig {
  static String get supabaseUrl => dotenv.env['SUPABASE_URL'] ?? '';
  static String get supabaseAnonKey => dotenv.env['SUPABASE_ANON_KEY'] ?? '';
  static String get aiApiBaseUrl =>
      dotenv.env['AI_API_BASE_URL'] ?? 'https://agentrouter.org/v1';
  static String get aiApiKey => dotenv.env['AI_API_KEY'] ?? '';
  static String get aiModel => dotenv.env['AI_MODEL'] ?? 'gpt-4o-mini';
  static double get aiTemperature =>
      double.tryParse(dotenv.env['AI_TEMPERATURE'] ?? '') ?? 0.4;
  static int get aiMaxTokens =>
      int.tryParse(dotenv.env['AI_MAX_TOKENS'] ?? '') ?? 800;

  static bool get isSupabaseConfigured =>
      supabaseUrl.startsWith('https://') && supabaseAnonKey.isNotEmpty;

  static bool get isAiConfigured =>
      aiApiKey.isNotEmpty &&
      aiApiKey != 'YOUR_AI_API_KEY' &&
      aiApiBaseUrl.startsWith('https://');

  static String get plantDiseaseApiBaseUrl =>
      dotenv.env['PLANT_DISEASE_API_BASE_URL'] ?? 'http://127.0.0.1:8000';
}

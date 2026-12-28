import '../features/weather/data/weather_repository.dart';
import '../features/weather/presentation/weather_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config/app_config.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/data/auth_repository.dart';
import '../features/auth/presentation/auth_cubit.dart';
// import '../features/auth/presentation/auth_page.dart';
import '../features/chat/data/ai_chat_repository.dart';
import '../features/chat/presentation/chat_cubit.dart';
import '../features/activities/data/activity_repository.dart';
import '../features/activities/presentation/activity_cubit.dart';
import '../features/activities/data/activity_repository.dart';
import '../features/activities/presentation/activity_cubit.dart';
// import '../navigation/main_shell.dart';
import '../app/startup_gate.dart';

class FarmAssistRoot extends StatelessWidget {
  const FarmAssistRoot({super.key, required this.supabaseClient});
  final SupabaseClient? supabaseClient;

  @override
  Widget build(BuildContext context) {
    if (supabaseClient == null) {
      return MaterialApp(
        title: 'Farmer',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const _ConfigurationPage(),
      );
    }

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>(
          create: (_) => AuthRepository(supabaseClient!),
        ),
        RepositoryProvider<WeatherRepository>(
          create: (_) => WeatherRepository(),
        ),
        RepositoryProvider<AiChatRepository>(
          create: (_) => AiChatRepository(
            baseUrl: AppConfig.aiApiBaseUrl,
            apiKey: AppConfig.aiApiKey,
            model: AppConfig.aiModel,
            temperature: AppConfig.aiTemperature,
            maxTokens: AppConfig.aiMaxTokens,
          ),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthCubit>(
            create: (context) => AuthCubit(context.read<AuthRepository>()),
          ),
          BlocProvider<WeatherCubit>(
            create: (context) => WeatherCubit(
              context.read<WeatherRepository>(),
            ),
          ),
          BlocProvider<ChatCubit>(
            create: (context) => ChatCubit(context.read<AiChatRepository>()),
          ),
          BlocProvider<ActivityCubit>(
            create: (_) => ActivityCubit(
              SupabaseActivityRepository(supabaseClient!),
              supabaseClient!,
            ),
          ),
          BlocProvider<ActivityCubit>(
            create: (_) => ActivityCubit(
              SupabaseActivityRepository(supabaseClient!),
              supabaseClient!,
            ),
          ),
        ],
        child: MaterialApp(
          title: 'FarmAssist',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          home: const StartupGate(),
        ),
      ),
    );
  }
}

class _ConfigurationPage extends StatelessWidget {
  const _ConfigurationPage();

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Farmer setup',
        theme: AppTheme.light,
        home: Scaffold(
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: const Padding(
                padding: EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.eco, size: 64, color: Color(0xFF12B981)),
                    SizedBox(height: 16),
                    Text('Configure Supabase',
                        style: TextStyle(
                            fontSize: 24, fontWeight: FontWeight.bold)),
                    SizedBox(height: 12),
                    Text(
                      'Copy .env.example to .env and enter your Supabase project URL and publishable key. The URL must look like https://YOUR_PROJECT_REF.supabase.co. Then restart the app.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

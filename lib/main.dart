import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'core/config/app_config.dart';
import 'features/activities/data/activity_repository.dart';
import 'features/activities/presentation/activity_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env', isOptional: true);

  if (AppConfig.isSupabaseConfigured) {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      publishableKey: AppConfig.supabaseAnonKey,
    );
  }

  final activityRepository = LocalActivityRepository();
  runApp(
    BlocProvider(
      create: (_) => ActivityCubit(activityRepository)..load(),
      child: FarmAssistRoot(
        supabaseClient:
            AppConfig.isSupabaseConfigured ? Supabase.instance.client : null,
      ),
    ),
  );
}

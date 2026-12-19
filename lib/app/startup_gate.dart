import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/auth/presentation/auth_cubit.dart';
import '../features/auth/presentation/auth_page.dart';
import '../features/dashboard/dashboard_page.dart';
import '../features/splash/presentation/pages/splash_page.dart';
import '../features/onboarding/presentation/pages/onboarding_page.dart';
import '../navigation/main_shell.dart';

class StartupGate extends StatefulWidget {
  const StartupGate({super.key});

  @override
  State<StartupGate> createState() => _StartupGateState();
}

class _StartupGateState extends State<StartupGate> {
  static const String _onboardingKey = 'onboarding_completed';

  bool _isReady = false;
  bool _needsOnboarding = false;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    final preferencesFuture = SharedPreferences.getInstance();

    // Keep Splash visible while its animation plays.
    await Future.delayed(const Duration(milliseconds: 2200));

    final preferences = await preferencesFuture;

    final completed = preferences.getBool(_onboardingKey) ?? false;

    if (!mounted) return;

    setState(() {
      _needsOnboarding = !completed;
      _isReady = true;
    });
  }

  Future<void> _completeOnboarding() async {
    final preferences = await SharedPreferences.getInstance();

    await preferences.setBool(_onboardingKey, true);

    if (!mounted) return;

    setState(() {
      _needsOnboarding = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // First: Splash
    if (!_isReady) {
      return const SplashPage();
    }

    // Second: Onboarding
    if (_needsOnboarding) {
      return OnboardingPage(
        onCompleted: _completeOnboarding,
      );
    }

    // Third: Authentication
    return BlocBuilder<AuthCubit, AuthStateData>(
      builder: (context, state) {
        if (state.status == AuthStatus.signedIn) {
          return const MainShell();
        }

        return const AuthPage();
      },
    );
  }
}

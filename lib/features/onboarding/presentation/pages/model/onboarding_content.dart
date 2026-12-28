import 'package:flutter/material.dart';

class OnboardingContent {
  const OnboardingContent({
    required this.animation,
    required this.title,
    required this.description,
  });

  final Widget animation; // was `final Lottie animaion;`
  final String title;
  final String description;
}

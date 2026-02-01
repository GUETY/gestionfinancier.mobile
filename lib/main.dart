import 'package:flutter/material.dart';
import 'themes/theme_app.dart';
import 'pages/onboarding/onboarding_pageview.dart';

void main() {
  runApp(const MonApp());
}

class MonApp extends StatelessWidget {
  const MonApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gestion Financier',
      theme: themeSombre,
      home: const OnboardingPageView(),
      debugShowCheckedModeBanner: false,
    );
  }
}

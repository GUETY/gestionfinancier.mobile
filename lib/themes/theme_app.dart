import 'package:flutter/material.dart';
import 'couleurs.dart';

ThemeData themeSombre = ThemeData(
  brightness: Brightness.dark,
  fontFamily: 'SpaceGrotesk',
  scaffoldBackgroundColor: AppCouleurs.fondSombre,
  primaryColor: AppCouleurs.primaire,
  textTheme: const TextTheme(
    bodyMedium: TextStyle(color: Colors.white),
  ),
);


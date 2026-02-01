import 'package:flutter/material.dart';
import '../../themes/couleurs.dart';
import '../../widgets/bouton_principal.dart';

import 'onboarding_etape_3.dart';


class OnboardingEtape2 extends StatelessWidget {
  final VoidCallback? onSuivant;
  const OnboardingEtape2({super.key, this.onSuivant});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppCouleurs.charbon,
      body: SafeArea(
        child: Column(
          children: [
            // Barre du haut
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 24, 24, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () {},
                    child: const Text(
                      'Passer',
                      style: TextStyle(
                        color: AppCouleurs.texteSecondaire,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Illustration
            Expanded(
              child: Center(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Halo bleu
                    Container(
                      width: 220,
                      height: 220,
                      decoration: BoxDecoration(
                        color: AppCouleurs.primaire.withOpacity(0.1),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppCouleurs.primaire.withOpacity(0.4),
                            blurRadius: 60,
                            spreadRadius: 10,
                          ),
                        ],
                      ),
                    ),
                    // Montagne stylisée avec drapeau
                    SizedBox(
                      width: 160,
                      height: 160,
                      child: Stack(
                        alignment: Alignment.topCenter,
                        children: [
                          // Montagne arrière
                          Positioned(
                            top: 40,
                            child: CustomPaint(
                              size: const Size(120, 90),
                              painter: _MontagnePainter(
                                color: AppCouleurs.primaire.withOpacity(0.2),
                                width: 120,
                                height: 90,
                              ),
                            ),
                          ),
                          // Montagne avant
                          Positioned(
                            top: 20,
                            child: CustomPaint(
                              size: const Size(90, 70),
                              painter: _MontagnePainter(
                                color: AppCouleurs.primaire.withOpacity(0.4),
                                width: 90,
                                height: 70,
                              ),
                            ),
                          ),
                          // Drapeau
                          Positioned(
                            top: 10,
                            child: Icon(Icons.flag, color: AppCouleurs.primaire, size: 36),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Texte principal
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Column(
                children: [
                  const Text(
                    'Atteignez vos objectifs',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "Qu'il s'agisse d'un voyage ou d'un fonds d'urgence, nous vous aidons à épargner intelligemment et à suivre vos progrès en temps réel.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppCouleurs.texteSecondaire,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
            // Bouton principal
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: BoutonPrincipal(
                texte: 'Suivant',
                icone: Icons.arrow_forward,
                onPressed: onSuivant ?? () {},
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

// Peintre personnalisé pour la montagne
class _MontagnePainter extends CustomPainter {
  final Color color;
  final double width;
  final double height;

  _MontagnePainter({required this.color, required this.width, required this.height});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(0, size.height)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
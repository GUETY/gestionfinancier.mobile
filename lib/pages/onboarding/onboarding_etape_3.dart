import 'package:flutter/material.dart';
import '../../themes/couleurs.dart';
import '../../widgets/bouton_principal.dart';
import '../welcome/welcome_page.dart';

class OnboardingEtape3 extends StatelessWidget {
  const OnboardingEtape3({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppCouleurs.charbon,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar avec retour et étape
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 24, 24, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new, color: AppCouleurs.texteSecondaire),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const Text(
                    'ÉTAPE 3 SUR 3',
                    style: TextStyle(
                      color: AppCouleurs.texteSecondaire,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(width: 40), // Pour équilibrer la barre
                ],
              ),
            ),
            // Illustration sécurité
            Expanded(
              child: Center(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Halo bleu
                    Container(
                      width: 260,
                      height: 260,
                      decoration: BoxDecoration(
                        color: AppCouleurs.primaire.withValues(alpha:0.2),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppCouleurs.primaire.withValues(alpha:0.3),
                            blurRadius: 80,
                            spreadRadius: 10,
                          ),
                        ],
                      ),
                    ),
                    // Anneaux
                    Container(
                      width: 220,
                      height: 220,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: AppCouleurs.primaire.withValues(alpha:0.2),
                          width: 2,
                        ),
                        shape: BoxShape.circle,
                      ),
                    ),
                    Container(
                      width: 170,
                      height: 170,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: AppCouleurs.primaire.withValues(alpha:0.4),
                          width: 2,
                        ),
                        shape: BoxShape.circle,
                      ),
                    ),
                    // Bouclier + empreinte
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: AppCouleurs.fondSombre.withValues(alpha:0.7),
                            borderRadius: BorderRadius.circular(32),
                            border: Border.all(
                              color: AppCouleurs.primaire.withValues(alpha:0.3),
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppCouleurs.primaire.withValues(alpha:0.2),
                                blurRadius: 30,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: const Center(
                            child: Icon(Icons.shield, color: AppCouleurs.primaire, size: 64),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppCouleurs.fondSombre,
                            border: Border.all(
                              color: AppCouleurs.primaire.withValues(alpha:0.5),
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: AppCouleurs.primaire.withValues(alpha:0.15),
                                blurRadius: 12,
                              ),
                            ],
                          ),
                          child: Icon(Icons.fingerprint, color: AppCouleurs.primaire, size: 36),
                        ),
                      ],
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
                    'Sécurité Maximale',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "Vos données sont protégées par un cryptage de niveau bancaire. Accédez à vos comptes en toute sérénité grâce à la biométrie.",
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
                texte: 'Commencer',
                icone: Icons.arrow_forward,
                onPressed: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (context) => const WelcomePage(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}


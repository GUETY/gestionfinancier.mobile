import 'package:flutter/material.dart';
import '../../themes/couleurs.dart';
import '../../widgets/bouton_principal.dart';
import 'onboarding_etape_2.dart';

class OnboardingEtape1 extends StatelessWidget {
  final VoidCallback? onSuivant;
  const OnboardingEtape1({super.key, this.onSuivant});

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
                    // Carte portefeuille + icônes flottantes
                    Container(
                      width: 180,
                      height: 180,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF1e2330), Color(0xFF111318)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(32),
                        border: Border.all(color: Colors.white12, width: 1),
                      ),
                      child: Stack(
                        children: [
                          // Icône portefeuille
                          Center(
                            child: Icon(Icons.account_balance_wallet,
                                color: AppCouleurs.primaire, size: 90),
                          ),
                          // Pièces flottantes
                          Positioned(
                            top: 16,
                            right: 16,
                            child: Icon(Icons.monetization_on,
                                color: AppCouleurs.jaune, size: 36, shadows: [
                              Shadow(
                                color: AppCouleurs.jaune.withOpacity(0.6),
                                blurRadius: 8,
                              )
                            ]),
                          ),
                          Positioned(
                            top: 60,
                            left: 8,
                            child: Icon(Icons.currency_bitcoin,
                                color: AppCouleurs.jauneClair, size: 28, shadows: [
                              Shadow(
                                color: AppCouleurs.jauneClair.withOpacity(0.6),
                                blurRadius: 8,
                              )
                            ]),
                          ),
                          Positioned(
                            bottom: 12,
                            right: 32,
                            child: Icon(Icons.local_florist,
                                color: AppCouleurs.jauneFonce, size: 24, shadows: [
                              Shadow(
                                color: AppCouleurs.jauneFonce.withOpacity(0.6),
                                blurRadius: 8,
                              )
                            ]),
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
                    'Suivez vos finances',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "Gérez vos dépenses et vos revenus en un clin d'œil grâce à un suivi automatisé et intuitif.",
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
import 'package:flutter/material.dart';
import 'dart:ui';
import '../auth/connexion_page.dart';
import '../auth/inscription_page.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: const Color(0xFF050B18),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      // Barre de statut
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              '9:41',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            Row(
                              children: const [
                                Icon(Icons.signal_cellular_alt, color: Colors.white, size: 18),
                                SizedBox(width: 4),
                                Icon(Icons.wifi, color: Colors.white, size: 18),
                                SizedBox(width: 4),
                                Icon(Icons.battery_full, color: Colors.white, size: 18),
                              ],
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: height * 0.04),
                      // Logo et texte
                      Column(
                        children: [
                          // Logo
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                width: 180,
                                height: 180,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF0A84FF).withValues(alpha: 0.18),
                                  shape: BoxShape.circle,
                                ),
                                child: BackdropFilter(
                                  filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
                                  child: Container(color: Colors.transparent),
                                ),
                              ),
                              Container(
                                width: 120,
                                height: 120,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.05),
                                  borderRadius: BorderRadius.circular(36),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.13),
                                    width: 1,
                                  ),
                                ),
                                child: Center(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      _BarreGraphique(hauteur: 22, opacite: 0.2),
                                      const SizedBox(width: 6),
                                      _BarreGraphique(hauteur: 38, opacite: 0.4),
                                      const SizedBox(width: 6),
                                      _BarreGraphique(
                                        hauteur: 44,
                                        opacite: 1,
                                        estPrimaire: true,
                                      ),
                                      const SizedBox(width: 6),
                                      _BarreGraphique(hauteur: 28, opacite: 0.6),
                                      const SizedBox(width: 6),
                                      _BarreGraphique(hauteur: 18, opacite: 0.3),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 40),
                          // Titre
                          const Text(
                            'BIENVENUE',
                            style: TextStyle(
                              fontFamily: 'Outfit',
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 18),
                          // Sous-titre
                          const Text(
                            "L'avenir de votre patrimoine\ncommence ici.",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 17,
                              fontWeight: FontWeight.w400,
                              color: Color(0xFF94A3B8),
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      // Boutons en bas
                      Padding(
                        padding: const EdgeInsets.only(bottom: 24),
                        child: Column(
                          children: [
                            // Bouton Se connecter
                            SizedBox(
                              width: width * 0.88,
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) => const ConnexionPage(),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: const Color(0xFF050B18),
                                  padding: const EdgeInsets.symmetric(vertical: 18),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(36),
                                  ),
                                  elevation: 0,
                                ),
                                child: const Text(
                                  'Se connecter',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 19,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            // Bouton S'inscrire (glass effect)
                            SizedBox(
                              width: width * 0.88,
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(36),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.13),
                                    width: 1,
                                  ),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(36),
                                  child: BackdropFilter(
                                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                                    child: ElevatedButton(
                                      onPressed: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (context) => const InscriptionPage(),
                                          ),
                                        );
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.white.withValues(alpha: 0.07),
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(vertical: 18),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(36),
                                        ),
                                        elevation: 0,
                                      ),
                                      child: const Text(
                                        "S'inscrire",
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 19,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 28),
                            // Séparateur
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Container(
                                      height: 1,
                                      color: Colors.white.withValues(alpha: 0.12),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 12),
                                    child: Text(
                                      'OU CONTINUER AVEC',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white.withValues(alpha: 0.32),
                                        letterSpacing: 2,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Container(
                                      height: 1,
                                      color: Colors.white.withValues(alpha: 0.12),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 18),
                            // Boutons sociaux
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _BoutonSocial(
                                  icone: Icons.g_mobiledata,
                                  onPressed: () {},
                                ),
                                const SizedBox(width: 18),
                                _BoutonSocial(
                                  icone: Icons.facebook,
                                  onPressed: () {},
                                ),
                                const SizedBox(width: 18),
                                _BoutonSocial(
                                  icone: Icons.fingerprint,
                                  onPressed: () {},
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            // Indicateur du bas
                            Container(
                              width: 110,
                              height: 4,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// Widget pour les barres du graphique
class _BarreGraphique extends StatelessWidget {
  final double hauteur;
  final double opacite;
  final bool estPrimaire;

  const _BarreGraphique({
    required this.hauteur,
    required this.opacite,
    this.estPrimaire = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: hauteur,
      decoration: BoxDecoration(
        color: estPrimaire
            ? const Color(0xFF0A84FF)
            : Colors.white.withValues(alpha: opacite),
        borderRadius: BorderRadius.circular(5),
        boxShadow: estPrimaire
            ? [
                BoxShadow(
                  color: const Color(0xFF0A84FF).withValues(alpha: 0.5),
                  blurRadius: 15,
                ),
              ]
            : null,
      ),
    );
  }
}

// Widget pour les boutons sociaux
class _BoutonSocial extends StatelessWidget {
  final IconData icone;
  final VoidCallback onPressed;

  const _BoutonSocial({
    required this.icone,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.13),
          width: 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Material(
            color: Colors.white.withValues(alpha: 0.07),
            child: InkWell(
              onTap: onPressed,
              child: Center(
                child: Icon(
                  icone,
                  color: Colors.white,
                  size: 26,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}



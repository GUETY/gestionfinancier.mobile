import 'package:flutter/material.dart';
import 'package:gestion_financier_mobile/pages/dashboard/dashboard_page.dart';

class SuccesInscriptionPage extends StatelessWidget {
  const SuccesInscriptionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101622),
      body: SafeArea(
        child: Stack(
          children: [
            // Dégradé radial d'arrière-plan
            Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.0,
                  colors: [
                    Color(0xFF1a2235),
                    Color(0xFF101622),
                  ],
                ),
              ),
            ),
            SingleChildScrollView(
              child: Column(
                children: [
                  // Top App Bar
                  Padding(
                    padding: const EdgeInsets.fromLTRB(0, 8, 0, 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.white54, size: 30),
                          onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
                        ),
                      ],
                    ),
                  ),
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Glow derrière l'image
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 256,
                              height: 256,
                              decoration: BoxDecoration(
                                color: const Color(0xFF0d59f2).withValues(alpha:0.2),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF0d59f2).withValues(alpha:0.2),
                                    blurRadius: 80,
                                  ),
                                ],
                              ),
                            ),
                            // Illustration principale
                            Container(
                              width: 280,
                              height: 280,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(24),
                                image: const DecorationImage(
                                  image: NetworkImage('https://lh3.googleusercontent.com/aida-public/AB6AXuDYstVuYnwXorM1fIU4I6_PsGT4NljmaiDPMc5q0LC2gUY3QgQFYqAxzkPJmpXmR5xY1Gf6_a13Bg2BjwZPIHpk-C8_ar1jKmHpjngcQwTocEoqzh8zsEN7ZBBG1qodstaYu5EOagbQ4x9Hpsg3SatrPR2G8x5kx_MbzlZO5GrBsPK7sdMvTDdGBlC6Yma1jlqWI4WRljnwsbBh5Ld9kqp_8WsjgGUCMPeToPQxVzY8-ncR0qn9-uBkwApR_9sOw6QjRW54lJ8YUqY'),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            // Floating icons/particles
                            Positioned(
                              top: 0,
                              right: 0,
                              child: Icon(Icons.savings, color: Colors.amber[400], size: 38),
                            ),
                            Positioned(
                              bottom: 40,
                              left: 0,
                              child: Icon(Icons.star, color: const Color(0xFF0d59f2).withValues(alpha:0.6), size: 28),
                            ),
                            Positioned(
                              top: 70,
                              left: 0,
                              child: Icon(Icons.auto_awesome, color: Colors.white.withValues(alpha:0.4), size: 22),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                        // Texte principal
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 24),
                          child: Text(
                            'Bienvenue à bord !',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontWeight: FontWeight.w800,
                              fontSize: 32,
                              color: Colors.white,
                              height: 1.1,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Sous-texte
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 32),
                          child: Text(
                            'Votre compte a été créé avec succès. Commençons à transformer vos finances ensemble.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontWeight: FontWeight.w500,
                              fontSize: 16,
                              color: Color(0xB3FFFFFF),
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Bouton d'action
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                    child: Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0d59f2),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: 8,
                              shadowColor: const Color(0xFF0d59f2).withValues(alpha:0.3),
                              textStyle: const TextStyle(
                                fontFamily: 'Manrope',
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                            onPressed: () {
                              // Aller au tableau de bord
                              Navigator.of(context).pushAndRemoveUntil(
                                MaterialPageRoute(builder: (context) => const DashboardPage()),
                                (route) => false,
                              );
                            },
                            child: const Text('Aller au Tableau de Bord'),
                          ),
                        ),
                        const SizedBox(height: 24),
                        // Indicateur iOS style
                        Center(
                          child: Container(
                            width: 64,
                            height: 5,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha:0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                        // Ajout d'un padding supplémentaire pour éviter l'overflow
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}



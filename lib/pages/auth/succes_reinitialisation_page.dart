import 'package:flutter/material.dart';
import 'package:gestion_financier_mobile/pages/dashboard/dashboard_page.dart'; // Ajoute cet import en haut
import 'package:url_launcher/url_launcher.dart';
import '../../widgets/status_animation_dialog.dart';

class SuccesReinitialisationPage extends StatefulWidget {
  const SuccesReinitialisationPage({super.key});

  @override
  State<SuccesReinitialisationPage> createState() => _SuccesReinitialisationPageState();
}

class _SuccesReinitialisationPageState extends State<SuccesReinitialisationPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  void _showStatusDialog(String message, {bool isError = false}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatusAnimationDialog(
          title: isError ? 'Erreur' : 'Succes !',
          message: message,
          isError: isError,
          onClose: () {
            Navigator.of(dialogContext).pop();
          },
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.elasticOut,
      ),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
      ),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101622),
      body: Stack(
        children: [
          // Background decorative elements
          ..._buildBackgroundParticles(),
          
          // Main content
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 16),
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Animated Success Icon with Glow
                          AnimatedBuilder(
                            animation: _animationController,
                            builder: (context, child) {
                              return Transform.scale(
                                scale: _scaleAnimation.value,
                                child: Opacity(
                                  opacity: _fadeAnimation.value,
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      // Outer glow (pulse animation)
                                      Container(
                                        width: 128,
                                        height: 128,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF22c55e).withValues(alpha: 0.2),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      Container(
                                        width: 80,
                                        height: 80,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF22c55e).withValues(alpha: 0.3),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      // Main icon circle
                                      Container(
                                        width: 96,
                                        height: 96,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF22c55e),
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color: const Color(0xFF22c55e).withValues(alpha: 0.4),
                                              blurRadius: 30,
                                              spreadRadius: 5,
                                            ),
                                          ],
                                        ),
                                        child: const Center(
                                          child: Icon(
                                            Icons.check,
                                            color: Colors.white,
                                            size: 60,
                                            weight: 700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 40),
                          // Title
                          FadeTransition(
                            opacity: _fadeAnimation,
                            child: const Text(
                              'Succès !',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'SpaceGrotesk',
                                fontWeight: FontWeight.bold,
                                fontSize: 36,
                                color: Colors.white,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Description
                          FadeTransition(
                            opacity: _fadeAnimation,
                            child: const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16),
                              child: Text(
                                'Votre mot de passe a été réinitialisé avec succès. Vous pouvez maintenant vous connecter à votre compte.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'SpaceGrotesk',
                                  fontWeight: FontWeight.normal,
                                  fontSize: 18,
                                  color: Color(0xFF94a3b8),
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // Bottom action area
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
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
                            shadowColor: const Color(0xFF0d59f2).withValues(alpha: 0.2),
                          ),
                          onPressed: () {
                            // Aller directement au tableau de bord
                            Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(builder: (context) => const DashboardPage()),
                              (route) => false,
                            );
                          },
                          child: const Text(
                            'Se connecter',
                            style: TextStyle(
                              fontFamily: 'SpaceGrotesk',
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Support link
                      RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          style: const TextStyle(
                            fontFamily: 'SpaceGrotesk',
                            fontSize: 12,
                            color: Color(0xFF64748b),
                          ),
                          children: [
                            const TextSpan(text: "Besoin d'aide ? "),
                            WidgetSpan(
                              child: GestureDetector(
                                onTap: () => _openSupport(),
                                child: const Text(
                                  'Contacter le support',
                                  style: TextStyle(
                                    fontFamily: 'SpaceGrotesk',
                                    fontWeight: FontWeight.w500,
                                    fontSize: 12,
                                    color: Color(0xFF0d59f2),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openSupport() async {
    // Prefer mailto link to open email client; fallback to support web page.
    final emailUri = Uri(
      scheme: 'mailto',
      path: 'support@votreapp.example',
      queryParameters: {
        'subject': 'Assistance - Réinitialisation mot de passe',
      },
    );

    try {
      if (await canLaunchUrl(emailUri)) {
        await launchUrl(emailUri);
        return;
      }
    } catch (_) {}

    // Fallback web support page
    final webUri = Uri.parse('https://www.votreapp.example/support');
    if (await canLaunchUrl(webUri)) {
      await launchUrl(webUri, mode: LaunchMode.externalApplication);
      return;
    }

    _showStatusDialog('Impossible d\'ouvrir le support sur cet appareil.', isError: true);
  }

  List<Widget> _buildBackgroundParticles() {
    final particles = <Widget>[];

    // Positions fixes pour les particules
    final positions = [
      {'top': 0.1, 'left': 0.1, 'color': const Color(0xFF0d59f2)},
      {'top': 0.2, 'right': 0.2, 'color': const Color(0xFF22c55e)},
      {'top': 0.4, 'left': 0.3, 'color': Colors.white},
      {'top': 0.6, 'right': 0.1, 'color': const Color(0xFF0d59f2)},
      {'top': 0.85, 'left': 0.15, 'color': Colors.white},
      {'top': 0.15, 'left': 0.8, 'color': const Color(0xFF22c55e)},
    ];

    for (var pos in positions) {
      particles.add(
        Positioned(
          top: MediaQuery.of(context).size.height * (pos['top'] as double),
          left: pos.containsKey('left')
              ? MediaQuery.of(context).size.width * (pos['left'] as double)
              : null,
          right: pos.containsKey('right')
              ? MediaQuery.of(context).size.width * (pos['right'] as double)
              : null,
          child: Container(
            width: 4,
            height: 4,
            decoration: BoxDecoration(
              color: (pos['color'] as Color).withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
          ),
        ),
      );
    }

    // Gradient blobs
    particles.addAll([
      Positioned(
        top: -MediaQuery.of(context).size.height * 0.1,
        left: -MediaQuery.of(context).size.width * 0.1,
        child: Container(
          width: MediaQuery.of(context).size.width * 0.4,
          height: MediaQuery.of(context).size.width * 0.4,
          decoration: BoxDecoration(
            color: const Color(0xFF0d59f2).withValues(alpha: 0.1),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0d59f2).withValues(alpha: 0.05),
                blurRadius: 120,
                spreadRadius: 40,
              ),
            ],
          ),
        ),
      ),
      Positioned(
        bottom: -MediaQuery.of(context).size.height * 0.1,
        right: -MediaQuery.of(context).size.width * 0.1,
        child: Container(
          width: MediaQuery.of(context).size.width * 0.5,
          height: MediaQuery.of(context).size.width * 0.5,
          decoration: BoxDecoration(
            color: const Color(0xFF22c55e).withValues(alpha: 0.05),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF22c55e).withValues(alpha: 0.03),
                blurRadius: 120,
                spreadRadius: 40,
              ),
            ],
          ),
        ),
      ),
    ]);

    return particles;
  }
}



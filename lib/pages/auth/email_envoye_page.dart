import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../widgets/status_animation_dialog.dart';

class EmailEnvoyePage extends StatelessWidget {
  const EmailEnvoyePage({super.key});

  void _showStatusDialog(BuildContext context, String message, {bool isError = false}) {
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

  Future<void> _openMailApp(BuildContext context) async {
    // Ouvre la boîte mail native de l'utilisateur
    final Uri emailLaunchUri = Uri(scheme: 'mailto');
    final canLaunch = await canLaunchUrl(emailLaunchUri);
    if (!context.mounted) return;

    if (canLaunch) {
      await launchUrl(emailLaunchUri);
    } else {
      _showStatusDialog(context, 'Impossible d’ouvrir l’application email.', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101622),
      body: SafeArea(
        child: Column(
          children: [
            // Top Navigation Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 8, 0, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const Expanded(child: SizedBox()),
                  const SizedBox(width: 48), // Pour équilibrer
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Success Indicator
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: const Color(0xFF10b981).withValues(alpha:0.1),
                        border: Border.all(
                          color: const Color(0xFF10b981).withValues(alpha:0.2),
                        ),
                        borderRadius: BorderRadius.circular(48),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF10b981).withValues(alpha:0.2),
                            blurRadius: 24,
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.check_circle,
                          color: Color(0xFF10b981),
                          size: 48,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    // Text Content
                    const Text(
                      'Email envoyé !',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'SpaceGrotesk',
                        fontWeight: FontWeight.bold,
                        fontSize: 32,
                        color: Colors.white,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        "Un lien de réinitialisation a été envoyé à votre adresse e-mail.\n\nCliquez sur 'Ouvrir mon application email' pour accéder à votre boîte de réception.\n\nDans l'email, cliquez sur le lien de réinitialisation : l'application s'ouvrira automatiquement sur la page de création du nouveau mot de passe.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'SpaceGrotesk',
                          fontWeight: FontWeight.normal,
                          fontSize: 16,
                          color: Color(0xFF90a4cb),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Action Buttons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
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
                          borderRadius: BorderRadius.circular(32),
                        ),
                        elevation: 8,
                        shadowColor: const Color(0xFF0d59f2).withValues(alpha:0.2),
                        textStyle: const TextStyle(
                          fontFamily: 'SpaceGrotesk',
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      onPressed: () => _openMailApp(context),
                      child: const Text('Ouvrir mon application email'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "Si le bouton ne fonctionne pas, ouvrez manuellement votre application mail (Gmail, Outlook, etc.) et vérifiez votre boîte de réception.\n\nCliquez sur le lien reçu pour revenir dans l'application.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF90a4cb),
                      fontFamily: 'SpaceGrotesk',
                      fontWeight: FontWeight.w400,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () => Navigator.of(context).popUntil((route) => route.isFirst),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        'Retour à la connexion',
                        style: TextStyle(
                          color: Color(0xFF90a4cb),
                          fontFamily: 'SpaceGrotesk',
                          fontWeight: FontWeight.w500,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}



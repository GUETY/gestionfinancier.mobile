import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/api_service.dart';
import 'widgets/status_animation_dialog.dart';

class ContactPage extends StatefulWidget {
  const ContactPage({super.key});

  @override
  State<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> {
  final TextEditingController _sujetController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  final ApiService _apiService = ApiService();
  bool _loading = false;

  static const String _supportEmail = 'derineguety295@gmail.com';

  @override
  void dispose() {
    _sujetController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _envoyerEmail() async {
    final sujet = _sujetController.text.trim();
    final message = _messageController.text.trim();

    if (sujet.isEmpty || message.isEmpty) {
      _showStatusDialog(
        'Veuillez renseigner le sujet et le message',
        isError: true,
      );
      return;
    }

    setState(() => _loading = true);
    try {
      await _apiService.envoyerMessageContact(sujet: sujet, message: message);

      _sujetController.clear();
      _messageController.clear();
      _showStatusDialog('Message envoyé au support avec succès');
    } catch (e) {
      final error = e.toString().replaceFirst('Exception: ', '').trim();
      _showStatusDialog(
        error.isEmpty ? 'Erreur lors de l\'envoi du message.' : error,
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _showStatusDialog(String message, {bool isError = false}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatusAnimationDialog(
          title: isError ? 'Erreur' : 'Succès !',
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
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101622),
      appBar: AppBar(
        backgroundColor: const Color(0xFF101622),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Nous contacter',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontFamily: 'Space Grotesk',
            fontSize: 20,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Notre équipe vous répond rapidement pour toute question ou assistance.',
                style: TextStyle(
                  color: Color(0xFF94a3b8),
                  fontSize: 14,
                  fontFamily: 'Space Grotesk',
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF181F2F),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0x1FFFFFFF)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.mail_outline, color: Color(0xFF0d59f2)),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        _supportEmail,
                        style: TextStyle(
                          color: Colors.white,
                          fontFamily: 'Space Grotesk',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () async {
                        await Clipboard.setData(const ClipboardData(text: _supportEmail));
                        if (!mounted) return;
                        _showStatusDialog('Adresse email copiée');
                      },
                      child: const Text('Copier'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              _FieldLabel('Sujet'),
              const SizedBox(height: 6),
              _InputField(
                controller: _sujetController,
                hintText: 'Ex: Problème de connexion',
                maxLines: 1,
              ),
              const SizedBox(height: 16),
              _FieldLabel('Message'),
              const SizedBox(height: 6),
              _InputField(
                controller: _messageController,
                hintText: 'Décrivez votre problème ou votre demande...',
                maxLines: 7,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0d59f2),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: _loading ? null : _envoyerEmail,
                  icon: const Icon(Icons.send),
                  label: _loading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Envoyer',
                          style: TextStyle(
                            fontFamily: 'Space Grotesk',
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                ),
              ),
              if (_loading) ...[
                const SizedBox(height: 10),
                const Text(
                  'Envoi en cours...',
                  style: TextStyle(
                    color: Color(0xFF94a3b8),
                    fontSize: 12,
                    fontFamily: 'Space Grotesk',
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;

  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: Color(0xFF94a3b8),
        fontWeight: FontWeight.w500,
        fontSize: 14,
        fontFamily: 'Space Grotesk',
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final int maxLines;

  const _InputField({
    required this.controller,
    required this.hintText,
    required this.maxLines,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1a2234),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x14FFFFFF)),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        style: const TextStyle(
          color: Colors.white,
          fontFamily: 'Space Grotesk',
          fontWeight: FontWeight.w500,
          fontSize: 15,
        ),
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: hintText,
          hintStyle: const TextStyle(
            color: Color(0xFF64748b),
            fontFamily: 'Space Grotesk',
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        ),
      ),
    );
  }
}



import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../../widgets/status_animation_dialog.dart';
import 'succes_reinitialisation_page.dart';


class NouveauMotDePassePage extends StatefulWidget {
  final String token;
  const NouveauMotDePassePage({super.key, required this.token});

  @override
  State<NouveauMotDePassePage> createState() => _NouveauMotDePassePageState();
}

class _NouveauMotDePassePageState extends State<NouveauMotDePassePage> {
  bool _loading = false;
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  // Critères de validation
  bool get _hasMinLength => _passwordController.text.length >= 8;
  bool get _hasDigit => _passwordController.text.contains(RegExp(r'\d'));
  bool get _hasSpecialChar => _passwordController.text.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));
  bool get _hasMixedCase => _passwordController.text.contains(RegExp(r'[a-z]')) && 
                             _passwordController.text.contains(RegExp(r'[A-Z]'));

  bool get _isPasswordValid => _hasMinLength && _hasDigit && _hasSpecialChar && _hasMixedCase;
  bool get _doPasswordsMatch => _passwordController.text == _confirmPasswordController.text && 
                                 _passwordController.text.isNotEmpty;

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
    _passwordController.addListener(() => setState(() {}));
    _confirmPasswordController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _resetPassword() async {
    if (!_isPasswordValid) {
      _showStatusDialog('Veuillez respecter tous les critères de sécurité', isError: true);
      return;
    }
    if (!_doPasswordsMatch) {
      _showStatusDialog('Les mots de passe ne correspondent pas', isError: true);
      return;
    }
    setState(() => _loading = true);
    try {
      await ApiService().reinitialiserMotDePasse(
        token: widget.token,
        nouveauMotDePasse: _passwordController.text,
      );
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const SuccesReinitialisationPage(),
          ),
        );
      }
    } catch (e) {
      _showStatusDialog('Erreur : ${e.toString()}', isError: true);
    } finally {
      if (mounted) setState(() => _loading = false);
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
                  const Expanded(
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.only(right: 48),
                        child: Text(
                          'Sécurité',
                          style: TextStyle(
                            color: Colors.white,
                            fontFamily: 'SpaceGrotesk',
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // Header Icon Section
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: Column(
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: const Color(0xFF0d59f2).withValues(alpha:0.1),
                              border: Border.all(
                                color: const Color(0xFF0d59f2).withValues(alpha:0.2),
                              ),
                              borderRadius: BorderRadius.circular(40),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF0d59f2).withValues(alpha:0.3),
                                  blurRadius: 20,
                                ),
                              ],
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.lock_reset,
                                color: Color(0xFF0d59f2),
                                size: 36,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'Nouveau Mot de Passe',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'SpaceGrotesk',
                              fontWeight: FontWeight.bold,
                              fontSize: 28,
                              color: Colors.white,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 32),
                            child: Text(
                              'Choisissez un mot de passe robuste pour protéger vos finances.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'SpaceGrotesk',
                                fontWeight: FontWeight.normal,
                                fontSize: 16,
                                color: Color(0xFF90a4cb),
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Form Section
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Nouveau mot de passe
                          const Text(
                            'Nouveau mot de passe',
                            style: TextStyle(
                              fontFamily: 'SpaceGrotesk',
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFF1b1f27),
                              border: Border.all(
                                color: const Color(0xFF3b4354),
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: TextField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              style: const TextStyle(
                                color: Colors.white,
                                fontFamily: 'SpaceGrotesk',
                                fontSize: 16,
                              ),
                              decoration: InputDecoration(
                                hintText: '••••••••••••',
                                hintStyle: const TextStyle(
                                  color: Color(0xFF9ca6ba),
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 16,
                                ),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword ? Icons.visibility : Icons.visibility_off,
                                    color: const Color(0xFF9ca6ba),
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _obscurePassword = !_obscurePassword;
                                    });
                                  },
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Confirmer le mot de passe
                          const Text(
                            'Confirmer le mot de passe',
                            style: TextStyle(
                              fontFamily: 'SpaceGrotesk',
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFF1b1f27),
                              border: Border.all(
                                color: const Color(0xFF3b4354),
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: TextField(
                              controller: _confirmPasswordController,
                              obscureText: _obscureConfirmPassword,
                              style: const TextStyle(
                                color: Colors.white,
                                fontFamily: 'SpaceGrotesk',
                                fontSize: 16,
                              ),
                              decoration: InputDecoration(
                                hintText: '••••••••••••',
                                hintStyle: const TextStyle(
                                  color: Color(0xFF9ca6ba),
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 16,
                                ),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscureConfirmPassword ? Icons.visibility : Icons.visibility_off,
                                    color: const Color(0xFF9ca6ba),
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _obscureConfirmPassword = !_obscureConfirmPassword;
                                    });
                                  },
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          // Requirements Checklist
                          const Text(
                            'CRITÈRES DE SÉCURITÉ',
                            style: TextStyle(
                              fontFamily: 'SpaceGrotesk',
                              fontWeight: FontWeight.w600,
                              fontSize: 11,
                              color: Color(0xFF5a6481),
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _buildRequirement(
                            'Au moins 8 caractères',
                            _hasMinLength,
                          ),
                          const SizedBox(height: 12),
                          _buildRequirement(
                            'Au moins un chiffre',
                            _hasDigit,
                          ),
                          const SizedBox(height: 12),
                          _buildRequirement(
                            'Un caractère spécial (@, #, !, etc.)',
                            _hasSpecialChar,
                          ),
                          const SizedBox(height: 12),
                          _buildRequirement(
                            'Majuscules et minuscules',
                            _hasMixedCase,
                          ),
                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Footer Button
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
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
                        shadowColor: const Color(0xFF0d59f2).withValues(alpha:0.25),
                      ),
                      onPressed: _isPasswordValid && _doPasswordsMatch && !_loading
                          ? _resetPassword
                          : null,
                      child: _loading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                Text(
                                  'Réinitialiser',
                                  style: TextStyle(
                                    fontFamily: 'SpaceGrotesk',
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                SizedBox(width: 8),
                                Icon(Icons.verified_user, size: 20),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'CRYPTAGE DE BOUT EN BOUT ACTIVÉ',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'SpaceGrotesk',
                      fontWeight: FontWeight.w500,
                      fontSize: 10,
                      color: Color(0xFF5a6481),
                      letterSpacing: 0.5,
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

  Widget _buildRequirement(String text, bool isMet) {
    return Row(
      children: [
        Icon(
          isMet ? Icons.check_circle : Icons.radio_button_unchecked,
          color: isMet ? const Color(0xFF10b981) : const Color(0xFF5a6481),
          size: 20,
        ),
        const SizedBox(width: 12),
        Text(
          text,
          style: TextStyle(
            fontFamily: 'SpaceGrotesk',
            fontWeight: FontWeight.w500,
            fontSize: 14,
            color: isMet ? const Color(0xFF10b981) : const Color(0xFF90a4cb),
          ),
        ),
      ],
    );
  }
}



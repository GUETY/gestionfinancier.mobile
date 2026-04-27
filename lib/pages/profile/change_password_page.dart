import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'widgets/status_animation_dialog.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final TextEditingController _currentController = TextEditingController();
  final TextEditingController _newController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();
  final ApiService _apiService = ApiService();

  bool _showCurrent = false;
  bool _showNew = false;
  bool _showConfirm = false;
  bool _loading = false;

  bool get has8 => _newController.text.length >= 8;
  bool get hasDigit => RegExp(r'[0-9]').hasMatch(_newController.text);
  bool get hasSpecial => RegExp(r'[!@#\$%^&*(),.?":{}|<>]').hasMatch(_newController.text);
  bool get hasUpperLower => RegExp(r'(?=.*[a-z])(?=.*[A-Z])').hasMatch(_newController.text);

  bool get _isPasswordStrong => has8 && hasDigit && hasSpecial && hasUpperLower;

  @override
  void initState() {
    super.initState();
    _newController.addListener(_onPasswordFieldsChanged);
    _confirmController.addListener(_onPasswordFieldsChanged);
  }

  @override
  void dispose() {
    _newController.removeListener(_onPasswordFieldsChanged);
    _confirmController.removeListener(_onPasswordFieldsChanged);
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _onPasswordFieldsChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _mettreAJourMotDePasse() async {
    final motDePasseActuel = _currentController.text.trim();
    final nouveauMotDePasse = _newController.text.trim();
    final confirmation = _confirmController.text.trim();

    if (motDePasseActuel.isEmpty || nouveauMotDePasse.isEmpty || confirmation.isEmpty) {
      _showStatusDialog('Veuillez remplir tous les champs', isError: true);
      return;
    }

    if (!_isPasswordStrong) {
      _showStatusDialog(
        'Le nouveau mot de passe ne respecte pas les critères de sécurité',
        isError: true,
      );
      return;
    }

    if (nouveauMotDePasse != confirmation) {
      _showStatusDialog('La confirmation du mot de passe ne correspond pas', isError: true);
      return;
    }

    if (motDePasseActuel == nouveauMotDePasse) {
      _showStatusDialog('Le nouveau mot de passe doit être différent de l\'ancien', isError: true);
      return;
    }

    setState(() => _loading = true);

    try {
      await _apiService.modifierMotDePasse(
        motDePasseActuel: motDePasseActuel,
        nouveauMotDePasse: nouveauMotDePasse,
      );

      if (!mounted) return;
      _showStatusDialog(
        'Mot de passe mis à jour avec succès',
        onClosed: () {
          Navigator.of(context).pop();
        },
      );
    } catch (e) {
      if (!mounted) return;
      _showStatusDialog(e.toString().replaceAll('Exception: ', ''), isError: true);
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _showStatusDialog(
    String message, {
    bool isError = false,
    VoidCallback? onClosed,
  }) {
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
            onClosed?.call();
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
          'Changer le mot de passe',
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
              const SizedBox(height: 12),
              _PasswordField(
                label: 'Mot de passe actuel',
                icon: Icons.lock,
                controller: _currentController,
                show: _showCurrent,
                onToggle: () => setState(() => _showCurrent = !_showCurrent),
              ),
              const SizedBox(height: 18),
              _PasswordField(
                label: 'Nouveau mot de passe',
                icon: Icons.lock_reset,
                controller: _newController,
                show: _showNew,
                onToggle: () => setState(() => _showNew = !_showNew),
              ),
              const SizedBox(height: 18),
              _PasswordField(
                label: 'Confirmer le nouveau mot de passe',
                icon: Icons.verified_user,
                controller: _confirmController,
                show: _showConfirm,
                onToggle: () => setState(() => _showConfirm = !_showConfirm),
              ),
              const SizedBox(height: 24),
              const Text(
                'CRITÈRES DE SÉCURITÉ',
                style: TextStyle(
                  color: Color(0xFF64748b),
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  fontFamily: 'Space Grotesk',
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 10),
              _CriteriaRow(
                met: has8,
                text: 'Au moins 8 caractères',
              ),
              _CriteriaRow(
                met: hasDigit,
                text: 'Au moins un chiffre (0-9)',
              ),
              _CriteriaRow(
                met: hasSpecial,
                text: 'Un caractère spécial (@, #, \$, etc.)',
              ),
              _CriteriaRow(
                met: hasUpperLower,
                text: 'Majuscules et minuscules',
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0d59f2),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    textStyle: const TextStyle(
                      fontFamily: 'Space Grotesk',
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                    elevation: 4,
                    shadowColor: const Color(0xFF0d59f2),
                  ),
                  onPressed: _loading ? null : _mettreAJourMotDePasse,
                  child: _loading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Mettre à jour le mot de passe'),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'En changeant votre mot de passe, vous serez déconnecté de vos autres appareils par mesure de sécurité.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF64748b),
                  fontSize: 13,
                  fontFamily: 'Space Grotesk',
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}

class _PasswordField extends StatelessWidget {
  final String label;
  final IconData icon;
  final TextEditingController controller;
  final bool show;
  final VoidCallback onToggle;

  const _PasswordField({
    required this.label,
    required this.icon,
    required this.controller,
    required this.show,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF94a3b8),
            fontWeight: FontWeight.w500,
            fontSize: 15,
            fontFamily: 'Space Grotesk',
          ),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1a2234),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Color(0x14FFFFFF)),
          ),
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Icon(icon, color: const Color(0xFF64748b)),
              ),
              Expanded(
                child: TextField(
                  controller: controller,
                  obscureText: !show,
                  style: const TextStyle(
                    color: Colors.white,
                    fontFamily: 'Space Grotesk',
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
              IconButton(
                icon: Icon(show ? Icons.visibility : Icons.visibility_off, color: const Color(0xFF64748b)),
                onPressed: onToggle,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CriteriaRow extends StatelessWidget {
  final bool met;
  final String text;
  const _CriteriaRow({required this.met, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.5),
      child: Row(
        children: [
          Icon(
            met ? Icons.check_circle : Icons.radio_button_unchecked,
            color: met ? Colors.greenAccent.shade400 : const Color(0xFF64748b),
            size: 20,
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              color: met ? Colors.greenAccent.shade400 : const Color(0xFF64748b),
              fontSize: 15,
              fontFamily: 'Space Grotesk',
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}



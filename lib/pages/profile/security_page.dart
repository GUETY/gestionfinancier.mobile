import 'package:flutter/material.dart';
import 'change_password_page.dart';

class SecurityPage extends StatefulWidget {
  const SecurityPage({super.key});

  @override
  State<SecurityPage> createState() => _SecurityPageState();
}

class _SecurityPageState extends State<SecurityPage> {
  bool _twoFA = true;
  bool _faceID = true;
  bool _isLoading = false;

  Future<void> _toggle2FA(bool value) async {
    if (value) {
      // Activation de 2FA
      final confirmed = await _showConfirmDialog(
        title: 'Activer l’authentification \u00e0 deux facteurs',
        message: 'Vous recevrez un code de vérification par SMS ou email \u00e0 chaque connexion.',
        confirmText: 'Activer',
        icon: Icons.verified_user,
      );
      if (confirmed) {
        setState(() => _isLoading = true);
        await Future.delayed(const Duration(milliseconds: 800));
        setState(() {
          _twoFA = true;
          _isLoading = false;
        });
        _showSuccessSnackBar('Authentification \u00e0 deux facteurs activ\u00e9e');
      }
    } else {
      // Désactivation de 2FA
      final confirmed = await _showConfirmDialog(
        title: 'Désactiver l’authentification \u00e0 deux facteurs',
        message: 'Votre compte sera moins sécurisé. Voulez-vous vraiment désactiver cette fonctionnalité ?',
        confirmText: 'Désactiver',
        icon: Icons.warning_amber_rounded,
        isWarning: true,
      );
      if (confirmed) {
        setState(() => _isLoading = true);
        await Future.delayed(const Duration(milliseconds: 800));
        setState(() {
          _twoFA = false;
          _isLoading = false;
        });
        _showSuccessSnackBar('Authentification \u00e0 deux facteurs désactivée');
      }
    }
  }

  Future<void> _toggleFaceID(bool value) async {
    if (value) {
      // Activation de Face ID
      final confirmed = await _showConfirmDialog(
        title: 'Activer Face ID',
        message: 'Vous pourrez déverrouiller l’application avec votre visage pour un accès rapide et sécurisé.',
        confirmText: 'Activer',
        icon: Icons.face,
      );
      if (confirmed) {
        setState(() => _isLoading = true);
        await Future.delayed(const Duration(milliseconds: 800));
        setState(() {
          _faceID = true;
          _isLoading = false;
        });
        _showSuccessSnackBar('Face ID activé');
      }
    } else {
      // Désactivation de Face ID
      final confirmed = await _showConfirmDialog(
        title: 'Désactiver Face ID',
        message: 'Vous devrez utiliser votre mot de passe pour vous connecter.',
        confirmText: 'Désactiver',
        icon: Icons.face_unlock_outlined,
        isWarning: true,
      );
      if (confirmed) {
        setState(() => _isLoading = true);
        await Future.delayed(const Duration(milliseconds: 800));
        setState(() {
          _faceID = false;
          _isLoading = false;
        });
        _showSuccessSnackBar('Face ID désactivé');
      }
    }
  }

  Future<bool> _showConfirmDialog({
    required String title,
    required String message,
    required String confirmText,
    required IconData icon,
    bool isWarning = false,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1e2638),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        contentPadding: const EdgeInsets.all(24),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: (isWarning ? Colors.orange : const Color(0xFF0d59f2)).withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: isWarning ? Colors.orange : const Color(0xFF0d59f2),
                size: 32,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
                fontFamily: 'Space Grotesk',
              ),
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF94a3b8),
                fontSize: 14,
                fontFamily: 'Space Grotesk',
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    style: TextButton.styleFrom(
                      backgroundColor: const Color(0xFF2d3748),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Annuler',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Space Grotesk',
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isWarning ? Colors.orange : const Color(0xFF0d59f2),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      confirmText,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Space Grotesk',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    return result ?? false;
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  fontFamily: 'Space Grotesk',
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF10b981),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        duration: const Duration(seconds: 2),
      ),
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
          'Sécurité et Mot de Passe',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontFamily: 'Space Grotesk',
            fontSize: 20,
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
          children: [
            const SizedBox(height: 24),
            // Bouclier
            Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0d59f2).withOpacity(0.10),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF0d59f2).withOpacity(0.4),
                          blurRadius: 30,
                        ),
                      ],
                      border: Border.all(color: const Color(0x660d59f2), width: 2),
                    ),
                  ),
                  const Icon(Icons.shield, color: Color(0xFF0d59f2), size: 54),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Protection active',
              style: TextStyle(
                fontFamily: 'Space Grotesk',
                fontWeight: FontWeight.bold,
                fontSize: 22,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 6),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                'Votre compte est sécurisé par un cryptage de niveau bancaire.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF94a3b8),
                  fontSize: 14,
                  fontFamily: 'Space Grotesk',
                ),
              ),
            ),
            const SizedBox(height: 28),
            // Cartes actions
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  _SecurityTile(
                    icon: Icons.key,
                    iconBg: const Color(0xFF0d59f2),
                    title: 'Changer le mot de passe',
                    subtitle: 'Dernière modification il y a 3 mois',
                    trailing: const Icon(Icons.chevron_right, color: Color(0xFF64748b)),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (context) => const ChangePasswordPage()),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  _SecuritySwitchTile(
                    icon: Icons.verified_user,
                    iconBg: const Color(0xFF0d59f2),
                    title: 'Authentification à deux facteurs',
                    subtitle: _twoFA
                        ? 'Activée - Compte sécurisé'
                        : 'Renforcez la sécurité de votre compte',
                    value: _twoFA,
                    onChanged: _isLoading ? null : (v) => _toggle2FA(v),
                  ),
                  const SizedBox(height: 12),
                  _SecuritySwitchTile(
                    icon: Icons.face,
                    iconBg: const Color(0xFF0d59f2),
                    title: 'Verrouillage par FaceID',
                    subtitle: _faceID
                        ? 'Activé - Accès biométrique'
                        : 'Accès rapide et sécurisé',
                    value: _faceID,
                    onChanged: _isLoading ? null : (v) => _toggleFaceID(v),
                  ),
                  const SizedBox(height: 12),
                  _SecurityTile(
                    icon: Icons.devices,
                    iconBg: const Color(0xFF0d59f2),
                    title: 'Appareils connectés',
                    subtitle: '2 appareils actifs',
                    trailing: const Icon(Icons.chevron_right, color: Color(0xFF64748b)),
                    onTap: () {},
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            // Conseil de sécurité
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0x1A0d59f2),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Color(0x330d59f2)),
                ),
                padding: const EdgeInsets.all(18),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Icon(Icons.info, color: Color(0xFF0d59f2)),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Conseil de sécurité',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              fontFamily: 'Space Grotesk',
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Nous vous recommandons de changer votre mot de passe tous les 6 mois pour maintenir une sécurité optimale de votre compte financier.',
                            style: TextStyle(
                              color: Color(0xFF94a3b8),
                              fontSize: 13,
                              fontFamily: 'Space Grotesk',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                'Vos données sont protégées par un chiffrement AES-256 bits.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF64748b),
                  fontSize: 12,
                  fontFamily: 'Space Grotesk',
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
          if (_isLoading)
            Container(
              color: Colors.black54,
              child: const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF0d59f2)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SecurityTile extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SecurityTile({
    required this.icon,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF1a2234),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Color(0x14FFFFFF)),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: iconBg.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconBg, size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      fontFamily: 'Space Grotesk',
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Color(0xFF94a3b8),
                      fontSize: 13,
                      fontFamily: 'Space Grotesk',
                    ),
                  ),
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 8),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}

class _SecuritySwitchTile extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  const _SecuritySwitchTile({
    required this.icon,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1a2234),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Color(0x14FFFFFF)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconBg.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconBg, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    fontFamily: 'Space Grotesk',
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF94a3b8),
                    fontSize: 13,
                    fontFamily: 'Space Grotesk',
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: const Color(0xFF0d59f2),
            inactiveTrackColor: const Color(0xFF64748b),
          ),
        ],
      ),
    );
  }
}

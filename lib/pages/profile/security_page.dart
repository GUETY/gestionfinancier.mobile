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
      body: SingleChildScrollView(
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
                    subtitle: 'Renforcez la sécurité de votre compte',
                    value: _twoFA,
                    onChanged: (v) => setState(() => _twoFA = v),
                  ),
                  const SizedBox(height: 12),
                  _SecuritySwitchTile(
                    icon: Icons.face,
                    iconBg: const Color(0xFF0d59f2),
                    title: 'Verrouillage par FaceID',
                    subtitle: 'Accès rapide et sécurisé',
                    value: _faceID,
                    onChanged: (v) => setState(() => _faceID = v),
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
  final ValueChanged<bool> onChanged;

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

import 'package:flutter/material.dart';

class HelpCenterPage extends StatelessWidget {
  const HelpCenterPage({super.key});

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
          'Centre d\'aide',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontFamily: 'Space Grotesk',
            fontSize: 20,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: const [
          _InfoCard(
            icon: Icons.lock_outline,
            title: 'Connexion et sécurité',
            description:
                'Problèmes de connexion, mot de passe oublié, validation du compte et gestion des accès Google.',
          ),
          _InfoCard(
            icon: Icons.sync_alt,
            title: 'Synchronisation des données',
            description:
                'Vérifiez votre réseau, la connexion du backend et la cohérence entre appareil et serveur.',
          ),
          _InfoCard(
            icon: Icons.account_balance_wallet_outlined,
            title: 'Transactions, budgets et objectifs',
            description:
                'Ajout, modification, suppression et affichage des données financières dans votre compte.',
          ),
          _InfoCard(
            icon: Icons.settings_outlined,
            title: 'Paramètres du compte',
            description:
                'Photo de profil, langue, devise, thème et préférences de notifications.',
          ),
          _InfoCard(
            icon: Icons.support_agent,
            title: 'Besoin d\'aide personnalisée ?',
            description:
                'Rendez-vous dans Nous contacter pour envoyer un message à l\'équipe support.',
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _InfoCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF181F2F),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x1FFFFFFF)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0x220d59f2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: const Color(0xFF0d59f2), size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      fontFamily: 'Space Grotesk',
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(
                      color: Color(0xFF94a3b8),
                      fontSize: 13,
                      height: 1.35,
                      fontFamily: 'Space Grotesk',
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



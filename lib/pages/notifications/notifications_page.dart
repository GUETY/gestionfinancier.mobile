import 'package:flutter/material.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF101622) : const Color(0xFFF5F6F8),
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const Expanded(
                    child: Text(
                      'Notifications',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Space Grotesk',
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {},
                    child: const Text(
                      'Tout marquer',
                      style: TextStyle(
                        color: Color(0xFF0d59f2),
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        fontFamily: 'Space Grotesk',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 24),
                children: [
                  _sectionTitle("AUJOURD'HUI"),
                  _notificationCard(
                    context,
                    icon: Icons.notifications_active,
                    iconBg: const Color(0xFF0d59f2).withOpacity(0.15),
                    iconColor: const Color(0xFF0d59f2),
                    title: 'Budget Alimentation',
                    subtitle: 'Vous avez consommé 100% de votre budget prévu pour ce mois.',
                    time: '10:30',
                    unread: true,
                  ),
                  _notificationCard(
                    context,
                    icon: Icons.account_balance_wallet,
                    iconBg: Colors.green.withOpacity(0.12),
                    iconColor: Colors.green,
                    title: 'Virement reçu',
                    subtitle: 'Un transfert de +1,250.00€ a été ajouté à votre compte principal.',
                    time: '08:15',
                  ),
                  _sectionTitle('HIER'),
                  _notificationCard(
                    context,
                    icon: Icons.warning,
                    iconBg: Colors.amber.withOpacity(0.12),
                    iconColor: Colors.amber,
                    title: 'Dépassement de seuil',
                    subtitle: 'Attention, vos dépenses de loisirs dépassent la moyenne habituelle.',
                    time: 'Hier',
                    faded: true,
                  ),
                  _notificationCard(
                    context,
                    icon: Icons.insights,
                    iconBg: const Color(0xFF0d59f2).withOpacity(0.10),
                    iconColor: const Color(0xFF0d59f2),
                    title: 'Rapport hebdomadaire',
                    subtitle: 'Votre résumé financier de la semaine dernière est maintenant disponible.',
                    time: 'Hier',
                    faded: true,
                  ),
                  _sectionTitle('PLUS ANCIEN'),
                  _notificationCard(
                    context,
                    icon: Icons.verified_user,
                    iconBg: Colors.grey.withOpacity(0.12),
                    iconColor: Colors.grey,
                    title: 'Sécurité du compte',
                    subtitle: 'Votre mot de passe a été modifié avec succès le 12 Octobre.',
                    time: '12/10',
                    faded: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 0, 8),
      child: Text(
        title,
        style: const TextStyle(
          color: Color(0xFF90a4cb),
          fontWeight: FontWeight.bold,
          fontSize: 13,
          fontFamily: 'Space Grotesk',
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _notificationCard(
    BuildContext context, {
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
    required String time,
    bool unread = false,
    bool faded = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Opacity(
      opacity: faded ? 0.8 : 1.0,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1a2233) : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border(
            left: BorderSide(
              color: unread ? const Color(0xFF0d59f2) : Colors.transparent,
              width: 4,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.07),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ListTile(
          leading: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: iconColor, size: 28),
          ),
          title: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    fontFamily: 'Space Grotesk',
                    color: Colors.white,
                  ),
                ),
              ),
              if (unread)
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(left: 6),
                  decoration: const BoxDecoration(
                    color: Color(0xFF0d59f2),
                    shape: BoxShape.circle,
                  ),
                ),
              Text(
                time,
                style: TextStyle(
                  color: Colors.grey[400],
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  fontFamily: 'Space Grotesk',
                ),
              ),
            ],
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isDark ? Colors.grey[400] : Colors.grey[700],
                fontSize: 13,
                fontFamily: 'Space Grotesk',
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          onTap: () {},
        ),
      ),
    );
  }
}

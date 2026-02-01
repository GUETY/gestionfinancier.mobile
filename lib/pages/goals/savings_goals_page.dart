import 'package:flutter/material.dart';
import '../../widgets/dashboard_nav_bar.dart';
import 'all_savings_projects_page.dart';
import 'add_savings_goal_page.dart';


class SavingsGoalsPage extends StatelessWidget {
  const SavingsGoalsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF101622) : const Color(0xFFF5F6F8),
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // TopAppBar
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
                            "Objectifs d'Épargne",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Space Grotesk',
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.more_vert, color: Colors.white),
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Stats Summary Card
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF0d59f2), Color(0xFF0a48c4)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.blue.withOpacity(0.15),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: const [
                              Icon(Icons.account_balance_wallet, color: Colors.white70, size: 20),
                              SizedBox(width: 6),
                              Text('Total Épargné', style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: const [
                              Text('24 500,00', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 32)),
                              SizedBox(width: 8),
                              Text('€', style: TextStyle(color: Colors.white70, fontSize: 20)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.10),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.white.withOpacity(0.10)),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                Icon(Icons.trending_up, color: Color(0xFF2dd4bf), size: 16),
                                SizedBox(width: 6),
                                Text('+12% ce mois-ci', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Section Header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Vos Projets', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white)),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const AllSavingsProjectsPage(),
                              ),
                            );
                          },
                          child: const Text('Voir tout', style: TextStyle(color: Color(0xFF0d59f2), fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                  // Goals List
                  Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: Column(
                      children: [
                        _goalCard(context,
                          image: 'car',
                          title: 'Nouvelle Voiture',
                          progress: 0.65,
                          amount: '13 000 € / 20 000 €',
                          daysLeft: '45 jours restants',
                          icon: Icons.directions_car,
                          color: Colors.blue,
                        ),
                        _goalCard(context,
                          image: 'beach',
                          title: "Vacances d'Été",
                          progress: 0.30,
                          amount: '1 500 € / 5 000 €',
                          daysLeft: '120 jours restants',
                          icon: Icons.beach_access,
                          color: Colors.teal,
                        ),
                        _goalCard(context,
                          image: 'coins',
                          title: "Fonds d'Urgence",
                          progress: 0.90,
                          amount: '9 000 € / 10 000 €',
                          daysLeft: 'Presque fini !',
                          icon: Icons.security,
                          color: Colors.blue,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Floating Action Button
            Positioned(
              bottom: 80,
              right: 24,
              child: FloatingActionButton(
                backgroundColor: const Color(0xFF0d59f2),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AddSavingsGoalPage(),
                    ),
                  );
                },
                child: const Icon(Icons.add, color: Colors.white, size: 32),
              ),
            ),
            // Barre de navigation en bas
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: DashboardNavBar(
                selectedIndex: 2, // 2 pour la page objectifs
                onItemTapped: (index) {
                  if (index == 0) {
                    Navigator.pushReplacementNamed(context, '/dashboard');
                  } else if (index == 1) {
                    Navigator.pushReplacementNamed(context, '/transactions');
                  } else if (index == 2) {
                    // Déjà sur la page objectifs
                  } else if (index == 3) {
                    Navigator.pushReplacementNamed(context, '/notifications');
                  } else if (index == 4) {
                    Navigator.pushReplacementNamed(context, '/stats');
                  } else if (index == 5) {
                    Navigator.pushReplacementNamed(context, '/profile');
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _goalCard(BuildContext context, {
    required String image,
    required String title,
    required double progress,
    required String amount,
    required String daysLeft,
    required IconData icon,
    required Color color,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF182234) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: isDark ? Colors.white10 : Colors.grey.shade200.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white)),
                  const SizedBox(height: 2),
                  Text(amount, style: TextStyle(color: isDark ? const Color(0xFF90a4cb) : Colors.grey[700], fontSize: 13, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.schedule, color: color, size: 16),
                      const SizedBox(width: 4),
                      Text(daysLeft, style: TextStyle(color: isDark ? const Color(0xFF90a4cb) : Colors.grey[700], fontSize: 12, fontWeight: FontWeight.w500)),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 40,
                      height: 40,
                      child: CircularProgressIndicator(
                        value: progress,
                        backgroundColor: Colors.white10,
                        valueColor: AlwaysStoppedAnimation<Color>(color),
                        strokeWidth: 4,
                      ),
                    ),
                    Text('${(progress * 100).round()}%', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.white)),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: 80,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0d59f2),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 10),
                      elevation: 0,
                    ),
                    onPressed: () {},
                    child: const Text('Ajouter', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

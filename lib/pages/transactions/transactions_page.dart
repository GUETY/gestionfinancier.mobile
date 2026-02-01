import 'package:flutter/material.dart';
import '../dashboard/dashboard_page.dart';
import '../notifications/notifications_page.dart';
import '../goals/savings_goals_page.dart';


class TransactionsPage extends StatelessWidget {
  const TransactionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  // Header
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 26),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                        const SizedBox(width: 4),
                        const Text(
                          'Toutes les Transactions',
                          style: TextStyle(
                            fontFamily: 'Plus Jakarta Sans',
                            fontWeight: FontWeight.bold,
                            fontSize: 24,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  // Search bar & filter
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 48,
                            decoration: BoxDecoration(
                              color: const Color(0x991f2937),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: Colors.white10, width: 1),
                            ),
                            child: Row(
                              children: [
                                const SizedBox(width: 16),
                                const Icon(Icons.search, color: Color(0xFF64748b)),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: TextField(
                                    style: const TextStyle(
                                      fontFamily: 'Plus Jakarta Sans',
                                      color: Colors.white,
                                      fontSize: 15,
                                    ),
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      hintText: 'Rechercher...',
                                      hintStyle: TextStyle(
                                        fontFamily: 'Plus Jakarta Sans',
                                        color: Color(0xFF64748b),
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: const Color(0x991f2937),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: Colors.white10, width: 1),
                          ),
                          child: const Icon(Icons.tune, color: Color(0xFF94a3b8)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Transactions list
                  _TransactionsSection(
                    title: "AUJOURD'HUI",
                    items: const [
                      _TransactionItem(
                        icon: Icons.shopping_cart,
                        iconBg: Color(0xFFFFB300),
                        iconColor: Color(0xFFFFB300),
                        title: 'Supermarché Casino',
                        subtitle: '14:20 • Alimentaire',
                        amount: '-50,00€',
                        amountColor: Colors.white,
                      ),
                      _TransactionItem(
                        icon: Icons.payments,
                        iconBg: Color(0xFF10B981),
                        iconColor: Color(0xFF10B981),
                        title: 'Virement Salaire',
                        subtitle: '09:00 • Revenus',
                        amount: '+2 500,00€',
                        amountColor: Color(0xFF10B981),
                      ),
                    ],
                  ),
                  _TransactionsSection(
                    title: 'HIER',
                    items: const [
                      _TransactionItem(
                        icon: Icons.local_gas_station,
                        iconBg: Color(0xFF38BDF8),
                        iconColor: Color(0xFF38BDF8),
                        title: 'Total Énergie',
                        subtitle: '18:45 • Transport',
                        amount: '-40,00€',
                        amountColor: Colors.white,
                      ),
                      _TransactionItem(
                        icon: Icons.restaurant,
                        iconBg: Color(0xFFF43F5E),
                        iconColor: Color(0xFFF43F5E),
                        title: 'Le Petit Bistrot',
                        subtitle: '12:30 • Loisirs',
                        amount: '-25,00€',
                        amountColor: Colors.white,
                      ),
                    ],
                  ),
                  _TransactionsSection(
                    title: '12 OCTOBRE',
                    items: const [
                      _TransactionItem(
                        icon: Icons.bolt,
                        iconBg: Color(0xFF6366F1),
                        iconColor: Color(0xFF6366F1),
                        title: 'EDF France',
                        subtitle: '02:15 • Factures',
                        amount: '-85,00€',
                        amountColor: Color(0xFFF43F5E),
                      ),
                      _TransactionItem(
                        icon: Icons.subscriptions,
                        iconBg: Color(0xFF8B5CF6),
                        iconColor: Color(0xFF8B5CF6),
                        title: 'Netflix Premium',
                        subtitle: '00:01 • Services',
                        amount: '-17,99€',
                        amountColor: Colors.white,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Navigation bar
            const _TransactionsNavBar(),
          ],
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 80),
        child: FloatingActionButton(
          onPressed: () {
            // TODO: Naviguer vers la page d'ajout de transaction ou afficher un modal
          },
          backgroundColor: const Color(0xFF6366F1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(Icons.add, size: 32, color: Colors.white),
        ),
      ),
    );
  }
}

class _TransactionsSection extends StatelessWidget {
  final String title;
  final List<_TransactionItem> items;
  const _TransactionsSection({required this.title, required this.items});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              title,
              style: const TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: Color(0xFF64748b),
                letterSpacing: 2,
                height: 2,
              ),
            ),
          ),
          const SizedBox(height: 8),
          ...items,
        ],
      ),
    );
  }
}

class _TransactionItem extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String amount;
  final Color amountColor;
  const _TransactionItem({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.amountColor,
  });
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 6),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF0f172a),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: const Color(0xFF1e293b), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.10),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: iconBg.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: iconBg.withOpacity(0.2), width: 1),
              ),
              child: Center(
                child: Icon(icon, color: iconColor, size: 28),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                      color: Color(0xFF64748b),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              amount,
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: amountColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
class _TransactionsNavBar extends StatelessWidget {
  const _TransactionsNavBar();
  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 16,
      right: 16,
      bottom: 16,
      child: Container(
        height: 72,
        decoration: BoxDecoration(
          color: const Color(0xCC0f172a),
          borderRadius: BorderRadius.circular(40),
          border: Border.all(color: Colors.white10, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            IconButton(
              icon: const Icon(Icons.home, color: Color(0xFF64748b), size: 28),
              onPressed: () {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const DashboardPage()),
                  (route) => false,
                );
              },
            ),
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: const Color(0xFF0ea5e9),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0ea5e9).withOpacity(0.3),
                    blurRadius: 20,
                  ),
                ],
              ),
              child: const Icon(Icons.account_balance_wallet, color: Color(0xFF020617), size: 28),
            ),
            IconButton(
              icon: const Icon(Icons.track_changes, color: Color(0xFF0d59f2), size: 28),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => const SavingsGoalsPage()),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.notifications, color: Color(0xFF64748b), size: 28),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => const NotificationsPage()),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.analytics, color: Color(0xFF64748b), size: 28),
              onPressed: () {},
            ),
            IconButton(
              icon: const Icon(Icons.settings, color: Color(0xFF64748b), size: 28),
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }
}

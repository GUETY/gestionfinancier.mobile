import 'package:flutter/material.dart';

class AllAccountsPage extends StatefulWidget {
  const AllAccountsPage({super.key});

  @override
  State<AllAccountsPage> createState() => _AllAccountsPageState();
}

class _AllAccountsPageState extends State<AllAccountsPage> {
  String _selectedFilter = 'Tous';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101622),
      body: Stack(
        children: [
          Column(
            children: [
              // Header
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF101622).withValues(alpha: 0.8),
                  border: const Border(
                    bottom: BorderSide(
                      color: Color(0xFF1e293b),
                      width: 1,
                    ),
                  ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Column(
                    children: [
                      const SizedBox(height: 12),
                      // Top bar
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: const Color(0xFF1e293b),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(20),
                                  onTap: () => Navigator.pop(context),
                                  child: const Icon(
                                    Icons.chevron_left,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                            const Expanded(
                              child: Text(
                                'Tous mes Comptes',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: const Color(0xFF1e293b),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(20),
                                  onTap: () {},
                                  child: const Icon(
                                    Icons.more_horiz,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Search bar
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Container(
                          height: 48,
                          decoration: BoxDecoration(
                            color: const Color(0xFF1e293b).withValues(alpha:0.5),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: TextField(
                            controller: _searchController,
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              hintText: 'Rechercher un compte...',
                              hintStyle: TextStyle(
                                color: Color(0xFF64748b),
                                fontSize: 14,
                              ),
                              prefixIcon: Icon(
                                Icons.search,
                                color: Color(0xFF64748b),
                              ),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Filters
                      SizedBox(
                        height: 36,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          children: [
                            _buildFilterChip('Tous'),
                            const SizedBox(width: 8),
                            _buildFilterChip('Courant'),
                            const SizedBox(width: 8),
                            _buildFilterChip('Épargne'),
                            const SizedBox(width: 8),
                            _buildFilterChip('Business'),
                            const SizedBox(width: 8),
                            _buildFilterChip('Espèces'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
              // Accounts list
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _AccountItem(
                      icon: Icons.account_balance,
                      iconBgColor: Colors.white,
                      iconColor: const Color(0xFF0f172a),
                      title: 'Compte Courant',
                      subtitle: 'Banque Principale • 4582',
                      amount: '€12,450.00',
                      variation: '+2.4%',
                      isPositive: true,
                      glowColor: const Color(0xFF0d59f2),
                    ),
                    const SizedBox(height: 16),
                    _AccountItem(
                      icon: Icons.savings,
                      iconBgColor: const Color(0xFF7c3aed).withValues(alpha:0.2),
                      iconColor: const Color(0xFFa78bfa),
                      title: 'Livret A',
                      subtitle: 'Épargne • 9012',
                      amount: '€8,300.50',
                      variation: '+0.8%',
                      isPositive: true,
                      glowColor: const Color(0xFF7c3aed),
                    ),
                    const SizedBox(height: 16),
                    _AccountItem(
                      icon: Icons.business_center,
                      iconBgColor: const Color(0xFF3b82f6).withValues(alpha:0.2),
                      iconColor: const Color(0xFF60a5fa),
                      title: 'Auto-Entrepreneur',
                      subtitle: 'Compte Pro • 3345',
                      amount: '€3,210.00',
                      variation: '-1.2%',
                      isPositive: false,
                      glowColor: const Color(0xFF3b82f6),
                    ),
                    const SizedBox(height: 16),
                    _AccountItem(
                      icon: Icons.payments,
                      iconBgColor: const Color(0xFF10b981).withValues(alpha:0.2),
                      iconColor: const Color(0xFF34d399),
                      title: 'Portefeuille Cash',
                      subtitle: 'Saisie manuelle',
                      amount: '€450.00',
                      variation: 'Stable',
                      isPositive: null,
                      glowColor: const Color(0xFF10b981),
                    ),
                    const SizedBox(height: 16),
                    _AccountItem(
                      icon: Icons.currency_bitcoin,
                      iconBgColor: const Color(0xFFf97316).withValues(alpha:0.2),
                      iconColor: const Color(0xFFfb923c),
                      title: 'Crypto Wallet',
                      subtitle: 'Digital Assets',
                      amount: '€2,482.15',
                      variation: '+12.5%',
                      isPositive: true,
                      glowColor: const Color(0xFFf97316),
                    ),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ],
          ),
          // Floating Action Button
          Positioned(
            right: 24,
            bottom: 120,
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: const Color(0xFF0d59f2),
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0d59f2).withValues(alpha:0.4),
                    blurRadius: 20,
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(32),
                  onTap: () {},
                  child: const Icon(
                    Icons.add,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF101622),
          border: Border(
            top: BorderSide(
              color: Color(0xFF1e293b),
              width: 1,
            ),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _NavBarItem(
                  icon: Icons.grid_view,
                  label: 'Tableau',
                  isSelected: false,
                  onTap: () {},
                ),
                _NavBarItem(
                  icon: Icons.account_balance_wallet,
                  label: 'Comptes',
                  isSelected: true,
                  onTap: () {},
                ),
                _NavBarItem(
                  icon: Icons.swap_horiz,
                  label: 'Virement',
                  isSelected: false,
                  onTap: () {},
                ),
                _NavBarItem(
                  icon: Icons.person,
                  label: 'Profil',
                  isSelected: false,
                  onTap: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    final isSelected = _selectedFilter == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = label;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF0d59f2) : const Color(0xFF1e293b),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF94a3b8),
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _AccountItem extends StatelessWidget {
  final IconData icon;
  final Color iconBgColor;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String amount;
  final String variation;
  final bool? isPositive;
  final Color glowColor;

  const _AccountItem({
    required this.icon,
    required this.iconBgColor,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.variation,
    required this.isPositive,
    required this.glowColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF1e293b).withValues(alpha:0.8),
            const Color(0xFF0f172a).withValues(alpha:0.9),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFF1e293b),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () {},
          child: Stack(
            children: [
              // Glow effect
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  width: 128,
                  height: 128,
                  decoration: BoxDecoration(
                    color: glowColor.withValues(alpha:0.05),
                    borderRadius: BorderRadius.circular(64),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: iconBgColor,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            icon,
                            color: iconColor,
                            size: 24,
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
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                subtitle,
                                style: const TextStyle(
                                  color: Color(0xFF64748b),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right,
                          color: Color(0xFF475569),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          amount,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isPositive == true
                                ? const Color(0xFF10b981).withValues(alpha:0.1)
                                : isPositive == false
                                    ? const Color(0xFFf43f5e).withValues(alpha:0.1)
                                    : const Color(0xFF1e293b),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (isPositive != null)
                                Icon(
                                  isPositive!
                                      ? Icons.trending_up
                                      : Icons.trending_down,
                                  color: isPositive!
                                      ? const Color(0xFF10b981)
                                      : const Color(0xFFf43f5e),
                                  size: 12,
                                ),
                              if (isPositive != null) const SizedBox(width: 4),
                              Text(
                                variation,
                                style: TextStyle(
                                  color: isPositive == true
                                      ? const Color(0xFF10b981)
                                      : isPositive == false
                                          ? const Color(0xFFf43f5e)
                                          : const Color(0xFF94a3b8),
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavBarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavBarItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isSelected ? const Color(0xFF0d59f2) : const Color(0xFF94a3b8),
            size: 24,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: isSelected ? const Color(0xFF0d59f2) : const Color(0xFF94a3b8),
              fontSize: 10,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}



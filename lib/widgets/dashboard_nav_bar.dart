import 'package:flutter/material.dart';

import '../pages/dashboard/dashboard_page.dart';
import '../pages/transactions/transactions_page.dart';
import '../pages/goals/savings_goals_page.dart';
import '../pages/notifications/notifications_page.dart';
import '../pages/stats/stats_page.dart';
import '../pages/profile/profile_page.dart';


class DashboardNavBar extends StatelessWidget {
  final int selectedIndex;
  final Function(int)? onItemTapped;
  const DashboardNavBar({Key? key, this.selectedIndex = 0, this.onItemTapped}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final List<_NavBarItemData> items = [
      _NavBarItemData(icon: Icons.home, page: const DashboardPage()),
      _NavBarItemData(icon: Icons.account_balance_wallet, page: const TransactionsPage()),
      _NavBarItemData(icon: Icons.track_changes, page: const SavingsGoalsPage()),
      _NavBarItemData(icon: Icons.notifications, page: const NotificationsPage()),
      _NavBarItemData(icon: Icons.analytics, page: const StatsPage()),
      _NavBarItemData(icon: Icons.settings, page: const ProfilePage()),
    ];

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
              color: Colors.black.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(items.length, (i) {
            final bool isActive = selectedIndex == i;
            if (isActive) {
              return AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.ease,
                margin: const EdgeInsets.symmetric(vertical: 8),
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFF0ea5e9),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: IconButton(
                  icon: Icon(
                    items[i].icon,
                    color: const Color(0xFF020617),
                    size: 28,
                  ),
                  onPressed: () {
                    if (onItemTapped != null) {
                      onItemTapped!(i);
                    } else {
                      Navigator.pushReplacement(
                        context,
                        PageRouteBuilder(
                          pageBuilder: (_, __, ___) => items[i].page,
                          transitionDuration: Duration.zero,
                          reverseTransitionDuration: Duration.zero,
                        ),
                      );
                    }
                  },
                  splashRadius: 28,
                ),
              );
            } else {
              return IconButton(
                icon: Icon(
                  items[i].icon,
                  color: const Color(0xFF64748b),
                  size: 28,
                ),
                onPressed: () {
                  if (onItemTapped != null) {
                    onItemTapped!(i);
                  } else {
                    Navigator.pushReplacement(
                      context,
                      PageRouteBuilder(
                        pageBuilder: (_, __, ___) => items[i].page,
                        transitionDuration: Duration.zero,
                        reverseTransitionDuration: Duration.zero,
                      ),
                    );
                  }
                },
                splashRadius: 28,
              );
            }
          }),
        ),
      ),
    );
  }
}

class _NavBarItemData {
  final IconData icon;
  final Widget page;
  const _NavBarItemData({required this.icon, required this.page});
}

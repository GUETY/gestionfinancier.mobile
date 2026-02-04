import 'package:flutter/material.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({Key? key}) : super(key: key);

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  // Liste des notifications avec leur état
  final List<Map<String, dynamic>> _notifications = [
    {
      'id': '1',
      'section': "AUJOURD'HUI",
      'icon': Icons.notifications_active,
      'iconBg': const Color(0xFF0d59f2),
      'title': 'Budget Alimentation',
      'subtitle': 'Vous avez consommé 100% de votre budget prévu pour ce mois.',
      'time': '10:30',
      'unread': true,
    },
    {
      'id': '2',
      'section': "AUJOURD'HUI",
      'icon': Icons.account_balance_wallet,
      'iconBg': Colors.green,
      'title': 'Virement reçu',
      'subtitle': 'Un transfert de +1,250.00€ a été ajouté à votre compte principal.',
      'time': '08:15',
      'unread': false,
    },
    {
      'id': '3',
      'section': 'HIER',
      'icon': Icons.warning,
      'iconBg': Colors.amber,
      'title': 'Dépassement de seuil',
      'subtitle': 'Attention, vos dépenses de loisirs dépassent la moyenne habituelle.',
      'time': 'Hier',
      'unread': false,
    },
    {
      'id': '4',
      'section': 'HIER',
      'icon': Icons.insights,
      'iconBg': const Color(0xFF0d59f2),
      'title': 'Rapport hebdomadaire',
      'subtitle': 'Votre résumé financier de la semaine dernière est maintenant disponible.',
      'time': 'Hier',
      'unread': false,
    },
    {
      'id': '5',
      'section': 'PLUS ANCIEN',
      'icon': Icons.verified_user,
      'iconBg': Colors.grey,
      'title': 'Sécurité du compte',
      'subtitle': 'Votre mot de passe a été modifié avec succès le 12 Octobre.',
      'time': '12/10',
      'unread': false,
    },
  ];

  void _deleteNotification(String id) {
    setState(() {
      _notifications.removeWhere((notif) => notif['id'] == id);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Notification supprimée'),
        backgroundColor: const Color(0xFF1e293b),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _toggleReadStatus(String id) {
    setState(() {
      final index = _notifications.indexWhere((notif) => notif['id'] == id);
      if (index != -1) {
        _notifications[index]['unread'] = !_notifications[index]['unread'];
      }
    });
  }

  void _markAllAsRead() {
    setState(() {
      for (var notification in _notifications) {
        notification['unread'] = false;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Toutes les notifications marquées comme lues'),
        backgroundColor: const Color(0xFF1e293b),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Map<String, List<Map<String, dynamic>>> get _groupedNotifications {
    final grouped = <String, List<Map<String, dynamic>>>{};
    for (var notification in _notifications) {
      final section = notification['section'] as String;
      if (!grouped.containsKey(section)) {
        grouped[section] = [];
      }
      grouped[section]!.add(notification);
    }
    return grouped;
  }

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
                    onPressed: _markAllAsRead,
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
              child: _notifications.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.notifications_off,
                            size: 64,
                            color: Colors.grey.withOpacity(0.5),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Aucune notification',
                            style: TextStyle(
                              fontFamily: 'Space Grotesk',
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.only(bottom: 24),
                      children: _groupedNotifications.entries.map((entry) {
                        final section = entry.key;
                        final notifications = entry.value;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _sectionTitle(section),
                            ...notifications.map((notification) {
                              return _SwipeableNotificationCard(
                                key: ValueKey(notification['id']),
                                notification: notification,
                                onDelete: () => _deleteNotification(notification['id']),
                                onToggleRead: () => _toggleReadStatus(notification['id']),
                              );
                            }).toList(),
                          ],
                        );
                      }).toList(),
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
}

class _SwipeableNotificationCard extends StatefulWidget {
  final Map<String, dynamic> notification;
  final VoidCallback onDelete;
  final VoidCallback onToggleRead;

  const _SwipeableNotificationCard({
    Key? key,
    required this.notification,
    required this.onDelete,
    required this.onToggleRead,
  }) : super(key: key);

  @override
  State<_SwipeableNotificationCard> createState() => _SwipeableNotificationCardState();
}

class _SwipeableNotificationCardState extends State<_SwipeableNotificationCard> with SingleTickerProviderStateMixin {
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;
  double _dragExtent = 0;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(1.0, 0.0),
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOut,
    ));
  }

  @override
  void dispose() {
    _slideController.dispose();
    super.dispose();
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    setState(() {
      _dragExtent += details.primaryDelta ?? 0;
    });
  }

  void _handleDragEnd(DragEndDetails details) {
    if (_dragExtent > 100) {
      _slideController.forward().then((_) => widget.onDelete());
    } else {
      setState(() {
        _dragExtent = 0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final notification = widget.notification;
    final isUnread = notification['unread'] as bool;
    
    return GestureDetector(
      onHorizontalDragUpdate: _handleDragUpdate,
      onHorizontalDragEnd: _handleDragEnd,
      child: Stack(
        children: [
          // Arrière-plan avec icône de suppression
          Positioned.fill(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.red.shade400,
                borderRadius: BorderRadius.circular(18),
              ),
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              child: const Icon(
                Icons.delete,
                color: Colors.white,
                size: 28,
              ),
            ),
          ),
          // Carte de notification avec animation
          AnimatedBuilder(
            animation: _slideController,
            builder: (context, child) {
              final offset = _slideController.isAnimating 
                  ? _slideAnimation.value.dx * MediaQuery.of(context).size.width
                  : _dragExtent;
              
              return Transform.translate(
                offset: Offset(offset, 0),
                child: child,
              );
            },
            child: MouseRegion(
              onEnter: (_) => setState(() => _isHovered = true),
              onExit: (_) => setState(() => _isHovered = false),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                transform: Matrix4.identity()
                  ..scale(_isHovered ? 1.02 : 1.0),
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1a2233) : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border(
                    left: BorderSide(
                      color: isUnread ? const Color(0xFF0d59f2) : Colors.transparent,
                      width: 4,
                    ),
                  ),
                  boxShadow: _isHovered
                      ? [
                          BoxShadow(
                            color: const Color(0xFF0d59f2).withOpacity(0.2),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : [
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
                      color: (notification['iconBg'] as Color).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      notification['icon'] as IconData,
                      color: notification['iconBg'] as Color,
                      size: 28,
                    ),
                  ),
                  title: Row(
                    children: [
                      Expanded(
                        child: Text(
                          notification['title'] as String,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            fontFamily: 'Space Grotesk',
                            color: Colors.white,
                          ),
                        ),
                      ),
                      if (isUnread)
                        Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.only(left: 6),
                          decoration: const BoxDecoration(
                            color: Color(0xFF0d59f2),
                            shape: BoxShape.circle,
                          ),
                        ),
                      const SizedBox(width: 8),
                      Text(
                        notification['time'] as String,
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
                      notification['subtitle'] as String,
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
                  trailing: IconButton(
                    icon: Icon(
                      isUnread ? Icons.mark_email_unread : Icons.mark_email_read,
                      color: isUnread ? const Color(0xFF0d59f2) : Colors.grey,
                    ),
                    onPressed: widget.onToggleRead,
                    tooltip: isUnread ? 'Marquer comme lu' : 'Marquer comme non lu',
                  ),
                  onTap: widget.onToggleRead,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

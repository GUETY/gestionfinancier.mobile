import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/notification_provider.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<NotificationProvider>(context, listen: false).chargerNotifications();
    });
  }

  IconData _getIconFromString(String? iconName) {
    switch (iconName) {
      case 'warning': return Icons.warning;
      case 'account_balance_wallet': return Icons.account_balance_wallet;
      case 'wallet': return Icons.account_balance_wallet;
      case 'insights': return Icons.insights;
      case 'trending_up': return Icons.trending_up;
      case 'trending_down': return Icons.trending_down;
      case 'payments': return Icons.payments;
      case 'verified_user': return Icons.verified_user;
      case 'celebration': return Icons.celebration;
      case 'shopping_bag': return Icons.shopping_bag;
      default: return Icons.notifications_active;
    }
  }

  Color _getColorFromString(String? colorName) {
    if (colorName != null && colorName.startsWith('#')) {
      final hex = colorName.replaceFirst('#', '');
      final normalized = hex.length == 6 ? 'FF$hex' : hex;
      final colorInt = int.tryParse(normalized, radix: 16);
      if (colorInt != null) {
        return Color(colorInt);
      }
    }

    switch (colorName) {
      case 'green': return Colors.green;
      case 'amber': return Colors.amber;
      case 'grey': return Colors.grey;
      case 'red': return const Color(0xFFF43F5E);
      default: return const Color(0xFF0d59f2);
    }
  }

  String _formatTimestamp(String? dateString) {
    if (dateString == null) return 'Maintenant';
    try {
      final date = DateTime.parse(dateString);
      final now = DateTime.now();
      final diff = now.difference(date);

      if (diff.inMinutes < 1) return 'Maintenant';
      if (diff.inMinutes < 60) return '${diff.inMinutes} min';
      if (diff.inHours < 24) return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
      if (diff.inDays == 1) return 'Hier';
      return '${date.day}/${date.month}';
    } catch (e) {
      return dateString;
    }
  }

  Future<void> _deleteNotification(String id) async {
    final provider = Provider.of<NotificationProvider>(context, listen: false);
    final success = await provider.supprimerNotification(id);
    
    if (success && mounted) {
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
  }

  Future<void> _toggleReadStatus(String id) async {
    final provider = Provider.of<NotificationProvider>(context, listen: false);
    await provider.marquerCommeLue(id);
  }

  Future<void> _markAllAsRead() async {
    final provider = Provider.of<NotificationProvider>(context, listen: false);
    await provider.marquerToutesCommeLues();
    
    if (mounted) {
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
  }

  Map<String, List<Map<String, dynamic>>> _groupNotifications(List<dynamic> notifications) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    final grouped = <String, List<Map<String, dynamic>>>{};

    for (var notification in notifications) {
      final dateString = notification['createdAt'] ?? notification['date'];
      final date = dateString != null ? DateTime.parse(dateString) : DateTime.now();
      final dateOnly = DateTime(date.year, date.month, date.day);

      String section;
      if (dateOnly == today) {
        section = "AUJOURD'HUI";
      } else if (dateOnly == yesterday) {
        section = 'HIER';
      } else {
        section = 'PLUS ANCIEN';
      }

      if (!grouped.containsKey(section)) {
        grouped[section] = [];
      }
      
      grouped[section]!.add({
        'id': notification['_id'],
        'iconRaw': notification['icone'],
        'icon': _getIconFromString(notification['icone']),
        'iconBg': _getColorFromString(notification['couleur']),
        'title': notification['titre'] ?? 'Notification',
        'subtitle': notification['message'] ?? '',
        'time': _formatTimestamp(dateString),
        'unread': notification['lue'] == false,
      });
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
                    onPressed: () => Navigator.of(context).pushReplacementNamed('/dashboard'),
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
                  Consumer<NotificationProvider>(
                    builder: (context, provider, child) {
                      return TextButton(
                        onPressed: provider.nombreNonLues > 0 ? _markAllAsRead : null,
                        child: Text(
                          'Tout marquer',
                          style: TextStyle(
                            color: provider.nombreNonLues > 0 ? const Color(0xFF0d59f2) : Colors.grey,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            fontFamily: 'Space Grotesk',
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Consumer<NotificationProvider>(
                builder: (context, provider, child) {
                  if (provider.chargement) {
                    return const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF0d59f2)),
                      ),
                    );
                  }

                  if (provider.notifications.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.notifications_off,
                            size: 64,
                            color: Colors.grey.withValues(alpha:0.5),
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
                    );
                  }

                  final grouped = _groupNotifications(provider.notifications);
                  return RefreshIndicator(
                    onRefresh: () => provider.chargerNotifications(),
                    color: const Color(0xFF0d59f2),
                    child: ListView(
                      padding: const EdgeInsets.only(bottom: 24),
                      children: grouped.entries.map((entry) {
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
                            }),
                          ],
                        );
                      }).toList(),
                    ),
                  );
                },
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
    super.key,
    required this.notification,
    required this.onDelete,
    required this.onToggleRead,
  });

  @override
  State<_SwipeableNotificationCard> createState() => _SwipeableNotificationCardState();
}

class _SwipeableNotificationCardState extends State<_SwipeableNotificationCard> with SingleTickerProviderStateMixin {
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;
  double _dragExtent = 0;
  bool _isHovered = false;

  bool _isEmoji(String? value) {
    if (value == null || value.isEmpty) return false;
    return value.runes.any((r) => r > 255);
  }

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
                  ..scaleByDouble(_isHovered ? 1.02 : 1.0, _isHovered ? 1.02 : 1.0, 1.0, 1.0),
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
                            color: const Color(0xFF0d59f2).withValues(alpha:0.2),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : [
                          BoxShadow(
                            color: Colors.black.withValues(alpha:0.07),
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
                      color: (notification['iconBg'] as Color).withValues(alpha:0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: _isEmoji(notification['iconRaw'] as String?)
                        ? Center(
                            child: Text(
                              notification['iconRaw'] as String,
                              style: const TextStyle(fontSize: 24),
                            ),
                          )
                        : Icon(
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



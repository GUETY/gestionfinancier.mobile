import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'add_expense_page.dart';
import 'add_income_page.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notification_provider.dart';
import '../../utils/currency_helper.dart';


class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key});

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late List<Animation<double>> _itemAnimations;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = 'Toutes';

  String _normalizeCategory(String value) {
    return value
        .toLowerCase()
        .trim()
        .replaceAll('é', 'e')
        .replaceAll('è', 'e')
        .replaceAll('ê', 'e')
        .replaceAll('ë', 'e')
        .replaceAll('à', 'a')
        .replaceAll('â', 'a')
        .replaceAll('ä', 'a')
        .replaceAll('î', 'i')
        .replaceAll('ï', 'i')
        .replaceAll('ô', 'o')
        .replaceAll('ö', 'o')
        .replaceAll('ù', 'u')
        .replaceAll('û', 'u')
        .replaceAll('ü', 'u')
        .replaceAll('ç', 'c');
  }

  String _canonicalCategory(String raw) {
    final normalized = _normalizeCategory(raw);

    if (normalized.contains('aliment')) return 'alimentation';
    if (normalized.contains('transport')) return 'transport';
    if (normalized.contains('loisir') || normalized.contains('divert')) return 'divertissement';
    if (normalized.contains('facture')) return 'factures';
    if (normalized.contains('service') || normalized.contains('abonnement')) return 'services';
    if (normalized.contains('revenu')) return 'revenus';

    return normalized;
  }

  @override
  void initState() {
    super.initState();
    // Initialiser le formatage des dates pour la locale française
    initializeDateFormatting('fr_FR', null);
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
    
    // Charger les transactions au démarrage
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TransactionProvider>(context, listen: false).chargerTransactions();
      Provider.of<TransactionProvider>(context, listen: false).chargerCategories();
      Provider.of<NotificationProvider>(context, listen: false).chargerNotifications();
    });
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    // Créer des animations décalées pour 8 items (2+2+2+2)
    _itemAnimations = List.generate(8, (index) {
      final start = index * 0.08;
      final end = start + 0.4;
      return CurvedAnimation(
        parent: _animationController,
        curve: Interval(start, end.clamp(0.0, 1.0), curve: Curves.easeOutCubic),
      );
    });

    _animationController.forward();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  // Convertir les transactions API en format d'affichage
  List<Map<String, dynamic>> _formatTransactions(List<dynamic> transactions) {
    final authProvider = context.read<AuthProvider>();
    final devise = authProvider.utilisateur?['devise'] ?? 'XOF';
    
    return transactions.map((t) {
      final type = t['type']?.toLowerCase() ?? 'depense';
      final montant = (t['montant'] ?? 0).toDouble();
      final categorie = t['categorie'] ?? {};
      final categorieNom = categorie['nom'] ?? 'Autre';
      final iconeCategorie = categorie['icone'] ?? '💰';
      final date = t['date'] != null ? DateTime.parse(t['date']) : DateTime.now();
      final isDepense = type == 'depense';
      final transactionColor = isDepense
          ? const Color(0xFFf43f5e)
          : const Color(0xFF34d399);
      
      return {
        'id': t['_id'],
        'icon': _getIconFromEmoji(iconeCategorie),
        'iconBg': transactionColor,
        'title': t['description'] ?? categorieNom,
        'subtitle': '${DateFormat('HH:mm').format(date)} • $categorieNom',
        'amount': CurrencyHelper.formatAmountWithSign(montant, devise, isExpense: isDepense),
        'amountColor': type == 'revenu' ? const Color(0xFF10B981) : Colors.white,
        'type': type,
        'category': categorieNom,
        'section': _getDateSection(date),
        'date': date,
      };
    }).toList();
  }

  String _getDateSection(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final transactionDate = DateTime(date.year, date.month, date.day);

    if (transactionDate == today) {
      return "AUJOURD'HUI";
    } else if (transactionDate == yesterday) {
      return 'HIER';
    } else {
      return DateFormat('d MMMM', 'fr_FR').format(date).toUpperCase();
    }
  }

  IconData _getIconFromEmoji(String emoji) {
    final normalized = emoji.trim().toLowerCase();

    // Couverture souple quand l'API envoie un nom de catégorie au lieu d'un emoji
    if (normalized.contains('shop') || normalized.contains('achat') || normalized.contains('boutique')) {
      return Icons.shopping_cart;
    }
    if (normalized.contains('sant') || normalized.contains('med')) {
      return Icons.local_hospital;
    }
    if (normalized.contains('loisir') || normalized.contains('divert') || normalized.contains('jeu')) {
      return Icons.sports_esports;
    }

    switch (normalized) {
      case '🛒':
      case '🛍️':
      case '🛍':
      case 'shopping':
      case 'shop':
      case 'shopping_cart':
      case 'cart':
      case 'achat':
      case 'achats':
        return Icons.shopping_cart;
      case '🍔':
      case 'alimentation':
      case 'nourriture':
      case 'restauration':
      case 'food':
        return Icons.restaurant;
      case '🚗':
      case 'transport':
      case 'déplacement':
      case 'deplacement':
      case 'carburant':
        return Icons.directions_car;
      case '💰':
      case 'argent':
      case 'revenu':
      case 'salaire':
        return Icons.monetization_on;
      case '💼':
      case 'travail':
      case 'emploi':
        return Icons.work;
      case '📈':
        return Icons.trending_up;
      case '💻':
        return Icons.laptop;
      case '🏅':
        return Icons.workspace_premium;
      case '🔁':
        return Icons.sync_alt;
      case '🏷️':
      case '🏷':
        return Icons.sell;
      case '🏘️':
      case '🏘':
        return Icons.apartment;
      case '📊':
        return Icons.bar_chart;
      case '💹':
        return Icons.show_chart;
      case '🤝':
        return Icons.volunteer_activism;
      case '🏥':
      case 'santé':
      case 'sante':
      case 'médical':
      case 'medical':
      case 'médecin':
      case 'medecin':
        return Icons.local_hospital;
      case '📚':
      case 'éducation':
      case 'education':
      case 'études':
      case 'etudes':
      case 'scolarité':
      case 'scolarite':
        return Icons.school;
      case '🎮':
      case 'loisir':
      case 'loisirs':
      case 'divertissement':
      case 'jeu':
      case 'jeux':
        return Icons.sports_esports;
      case '✈️':
      case '✈':
      case 'voyage':
      case 'vacances':
        return Icons.flight;
      case '🏠':
      case 'maison':
      case 'logement':
      case 'loyer':
        return Icons.home;
      case '💡':
      case 'facture':
      case 'factures':
      case 'électricité':
      case 'electricite':
      case 'énergie':
      case 'energie':
        return Icons.lightbulb;
      case '📱':
      case 'téléphone':
      case 'telephone':
      case 'mobile':
      case 'internet':
        return Icons.phone_android;
      case '🎬':
      case 'cinéma':
      case 'cinema':
      case 'film':
      case 'films':
        return Icons.movie;
      case '👕':
      case 'vêtement':
      case 'vetement':
      case 'vêtements':
      case 'vetements':
      case 'mode':
        return Icons.checkroom;
      case '🎁':
      case 'cadeau':
      case 'cadeaux':
        return Icons.card_giftcard;
      case '💳':
      case 'banque':
      case 'carte':
      case 'carte bancaire':
        return Icons.credit_card;
      case '📦':
      case 'colis':
      case 'livraison':
        return Icons.inventory_2;
      default:
        return Icons.attach_money;
    }
  }

  List<Map<String, dynamic>> _getFilteredTransactions(List<dynamic> transactions) {
    final formatted = _formatTransactions(transactions);
    return formatted.where((transaction) {
      final matchesSearch = _searchQuery.isEmpty ||
          transaction['title'].toString().toLowerCase().contains(_searchQuery) ||
          transaction['category'].toString().toLowerCase().contains(_searchQuery);

      final selectedCanonical = _canonicalCategory(_selectedCategory);
      final transactionCategoryCanonical = _canonicalCategory(transaction['category'].toString());
      final transactionType = transaction['type']?.toString().toLowerCase() ?? 'depense';

      final matchesCategory = _selectedCategory == 'Toutes' ||
          (selectedCanonical == 'revenus' && transactionType == 'revenu') ||
          transactionCategoryCanonical == selectedCanonical;
      
      return matchesSearch && matchesCategory;
    }).toList();
  }

  Map<String, List<Map<String, dynamic>>> _groupTransactions(List<Map<String, dynamic>> transactions) {
    final grouped = <String, List<Map<String, dynamic>>>{};
    for (var transaction in transactions) {
      final section = transaction['section'] as String;
      if (!grouped.containsKey(section)) {
        grouped[section] = [];
      }
      grouped[section]!.add(transaction);
    }
    return grouped;
  }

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
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: const Color(0xFF1e293b),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFF334155),
                              width: 1,
                            ),
                          ),
                          child: IconButton(
                            icon: const Icon(
                              Icons.arrow_back,
                              color: Colors.white,
                              size: 20,
                            ),
                            padding: EdgeInsets.zero,
                            onPressed: () {
                              Navigator.of(context).pushReplacementNamed('/dashboard');
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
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
                                    controller: _searchController,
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
                                if (_searchQuery.isNotEmpty)
                                  IconButton(
                                    icon: const Icon(Icons.clear, color: Color(0xFF64748b)),
                                    onPressed: () {
                                      _searchController.clear();
                                    },
                                  ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        GestureDetector(
                          onTap: () {
                            showModalBottomSheet(
                              context: context,
                              backgroundColor: Colors.transparent,
                              builder: (context) => _FilterSheet(
                                selectedCategory: _selectedCategory,
                                onCategorySelected: (category) {
                                  setState(() {
                                    _selectedCategory = category;
                                  });
                                  Navigator.pop(context);
                                },
                              ),
                            );
                          },
                          child: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: _selectedCategory != 'Toutes'
                                  ? const Color(0xFF0d59f2).withValues(alpha: 0.2)
                                  : const Color(0x991f2937),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: _selectedCategory != 'Toutes'
                                    ? const Color(0xFF0d59f2)
                                    : Colors.white10,
                                width: 1,
                              ),
                            ),
                            child: Icon(
                              Icons.tune,
                              color: _selectedCategory != 'Toutes'
                                  ? const Color(0xFF0d59f2)
                                  : const Color(0xFF94a3b8),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Transactions list
                  Consumer<TransactionProvider>(
                    builder: (context, transactionProvider, child) {
                      if (transactionProvider.chargement) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(32),
                            child: CircularProgressIndicator(
                              color: Color(0xFF0d59f2),
                            ),
                          ),
                        );
                      }

                      if (transactionProvider.erreur != null) {
                        return Padding(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            children: [
                              Icon(
                                Icons.error_outline,
                                size: 64,
                                color: Colors.red.withValues(alpha: 0.5),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                transactionProvider.erreur!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontFamily: 'Plus Jakarta Sans',
                                  fontSize: 16,
                                  color: Colors.red,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      final filteredTransactions = _getFilteredTransactions(transactionProvider.transactions);
                      final groupedTransactions = _groupTransactions(filteredTransactions);

                      if (filteredTransactions.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            children: [
                              Icon(
                                Icons.receipt_long_outlined,
                                size: 64,
                                color: const Color(0xFF64748b).withValues(alpha: 0.5),
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'Aucune transaction',
                                style: TextStyle(
                                  fontFamily: 'Plus Jakarta Sans',
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF64748b),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Commencez par ajouter vos premi\u00e8res transactions',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Plus Jakarta Sans',
                                  fontSize: 14,
                                  color: const Color(0xFF64748b).withValues(alpha: 0.7),
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      return Column(
                        children: groupedTransactions.entries.map((entry) {
                          final section = entry.key;
                          final transactions = entry.value;
                          return _TransactionsSection(
                            title: section,
                            items: transactions.asMap().entries.map((e) {
                              final index = e.key;
                              final transaction = e.value;
                              return _AnimatedTransactionItem(
                                animation: _itemAnimations[index.clamp(0, 7)],
                                icon: transaction['icon'] as IconData,
                                iconBg: transaction['iconBg'] as Color,
                                iconColor: transaction['iconBg'] as Color,
                                title: transaction['title'] as String,
                                subtitle: transaction['subtitle'] as String,
                                amount: transaction['amount'] as String,
                                amountColor: transaction['amountColor'] as Color,
                              );
                            }).toList(),
                          );
                        }).toList(),
                      );
                    },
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
        padding: const EdgeInsets.only(bottom: 88),
        child: FloatingActionButton(
          onPressed: () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (context) => const _QuickActionsSheet(),
            );
          },
          backgroundColor: const Color(0xFF0d59f2),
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
  final List<Widget> items;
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

class _AnimatedTransactionItem extends StatefulWidget {
  final Animation<double> animation;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String amount;
  final Color amountColor;

  const _AnimatedTransactionItem({
    required this.animation,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.amountColor,
  });

  @override
  State<_AnimatedTransactionItem> createState() => _AnimatedTransactionItemState();
}

class _AnimatedTransactionItemState extends State<_AnimatedTransactionItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.animation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset((1 - widget.animation.value) * 60, 0),
          child: Opacity(
            opacity: widget.animation.value,
            child: child,
          ),
        );
      },
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTap: () {
            // Navigation vers les détails de la transaction
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 6),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              transform: Matrix4.identity()
                ..translateByDouble(0.0, _isHovered ? -4.0 : 0.0, 0.0, 1.0)
                ..scaleByDouble(_isHovered ? 1.02 : 1.0, _isHovered ? 1.02 : 1.0, 1.0, 1.0),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF0f172a),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: _isHovered
                      ? widget.iconBg.withValues(alpha: 0.3)
                      : const Color(0xFF1e293b),
                  width: 1,
                ),
                boxShadow: _isHovered
                    ? [
                        BoxShadow(
                          color: widget.iconBg.withValues(alpha: 0.2),
                          blurRadius: 20,
                          spreadRadius: 0,
                          offset: const Offset(0, 8),
                        ),
                      ]
                    : [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.10),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
              ),
              child: Row(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: widget.iconBg.withValues(alpha: _isHovered ? 0.2 : 0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: widget.iconBg.withValues(alpha: _isHovered ? 0.4 : 0.2),
                        width: 1,
                      ),
                    ),
                    child: Center(
                      child: Icon(widget.icon, color: widget.iconColor, size: 28),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: const TextStyle(
                            fontFamily: 'Plus Jakarta Sans',
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.subtitle,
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
                    widget.amount,
                    style: TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: widget.amountColor,
                    ),
                  ),
                  if (_isHovered)
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: Icon(
                        Icons.arrow_forward_ios,
                        color: widget.iconBg,
                        size: 16,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ignore: unused_element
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
              color: Colors.black.withValues(alpha: 0.10),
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
                color: iconBg.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: iconBg.withValues(alpha: 0.2), width: 1),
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

  void _naviguerVers(BuildContext context, int index) {
    if (index == 1) return; // Déjà sur la page transactions
    
    String routeName;
    switch (index) {
      case 0:
        routeName = '/dashboard';
        break;
      case 2:
        routeName = '/goals';
        break;
      case 3:
        routeName = '/notifications';
        break;
      case 4:
        routeName = '/stats';
        break;
      case 5:
        routeName = '/profile';
        break;
      default:
        return;
    }
    
    Navigator.of(context).pushReplacementNamed(routeName);
  }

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
              color: Colors.black.withValues(alpha: 0.25),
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
              onPressed: () => _naviguerVers(context, 0),
            ),
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: const Color(0xFF0ea5e9),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0ea5e9).withValues(alpha: 0.3),
                    blurRadius: 20,
                  ),
                ],
              ),
              child: const Icon(Icons.account_balance_wallet, color: Color(0xFF020617), size: 28),
            ),
            IconButton(
              icon: const Icon(Icons.track_changes, color: Color(0xFF64748b), size: 28),
              onPressed: () => _naviguerVers(context, 2),
            ),
            Stack(
              children: [
                IconButton(
                  icon: const Icon(Icons.notifications, color: Color(0xFF64748b), size: 28),
                  onPressed: () => _naviguerVers(context, 3),
                ),
                Positioned(
                  right: 6,
                  top: 6,
                  child: Consumer<NotificationProvider>(
                    builder: (context, notifProvider, child) {
                      final count = notifProvider.nombreNonLues;
                      if (count == 0) return const SizedBox.shrink();

                      return Container(
                        padding: const EdgeInsets.all(4),
                        constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF43F5E),
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFF0f172a), width: 2),
                        ),
                        child: Text(
                          count > 9 ? '9+' : count.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            IconButton(
              icon: const Icon(Icons.analytics, color: Color(0xFF64748b), size: 28),
              onPressed: () => _naviguerVers(context, 4),
            ),
            IconButton(
              icon: const Icon(Icons.settings, color: Color(0xFF64748b), size: 28),
              onPressed: () => _naviguerVers(context, 5),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterSheet extends StatelessWidget {
  final String selectedCategory;
  final Function(String) onCategorySelected;

  const _FilterSheet({
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    final categories = [
      {'name': 'Toutes', 'icon': Icons.grid_view, 'color': const Color(0xFF94a3b8)},
      {'name': 'Alimentaire', 'icon': Icons.shopping_cart, 'color': const Color(0xFFFFB300)},
      {'name': 'Transport', 'icon': Icons.local_gas_station, 'color': const Color(0xFF38BDF8)},
      {'name': 'Loisirs', 'icon': Icons.restaurant, 'color': const Color(0xFFF43F5E)},
      {'name': 'Factures', 'icon': Icons.bolt, 'color': const Color(0xFF6366F1)},
      {'name': 'Services', 'icon': Icons.subscriptions, 'color': const Color(0xFF8B5CF6)},
      {'name': 'Revenus', 'icon': Icons.payments, 'color': const Color(0xFF10B981)},
    ];

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.8,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF0f172a),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        border: Border.all(color: const Color(0xFF1e293b)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 24,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Container(
              height: 6,
              width: 48,
              decoration: BoxDecoration(
                color: const Color(0xFF334155),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Title
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                Icon(Icons.tune, color: Color(0xFF0d59f2), size: 28),
                SizedBox(width: 12),
                Text(
                  'Filtrer par catégorie',
                  style: TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // Categories - Scrollable
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 32),
              child: Column(
                children: categories.map((category) {
                  final isSelected = selectedCategory == category['name'];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () => onCategorySelected(category['name'] as String),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? (category['color'] as Color).withValues(alpha: 0.15)
                                : const Color(0xFF1e293b).withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected
                                  ? category['color'] as Color
                                  : const Color(0xFF334155),
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: (category['color'] as Color).withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  category['icon'] as IconData,
                                  color: category['color'] as Color,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(
                                  category['name'] as String,
                                  style: TextStyle(
                                    fontFamily: 'Plus Jakarta Sans',
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                    fontSize: 16,
                                    color: isSelected ? Colors.white : const Color(0xFF94a3b8),
                                  ),
                                ),
                              ),
                              if (isSelected)
                                Icon(
                                  Icons.check_circle,
                                  color: category['color'] as Color,
                                  size: 24,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionsSheet extends StatelessWidget {
  const _QuickActionsSheet();

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        // Backdrop with blur effect
        GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: Container(
            color: const Color(0xFF101622).withValues(alpha: 0.8),
            height: MediaQuery.of(context).size.height,
          ),
        ),
        // Bottom Sheet
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF101622).withValues(alpha: 0.95),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: const Border(top: BorderSide(color: Colors.white10)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.25),
                blurRadius: 24,
                offset: const Offset(0, -8),
              ),
            ],
          ),
          padding: const EdgeInsets.only(top: 12, bottom: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                height: 6,
                width: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFF314368).withValues(alpha:0.5),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                "ACTIONS RAPIDES",
                style: TextStyle(
                  color: Color(0xFF90a4cb),
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 24),
              // Action buttons
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _ActionButton(
                      color: const Color(0xFF0d59f2),
                      icon: Icons.shopping_bag,
                      label: "Dépense",
                      onTap: () async {
                        Navigator.of(context).pop();
                        final result = await Navigator.of(context).push(
                          PageRouteBuilder(
                            pageBuilder: (context, animation, secondaryAnimation) {
                              return const AddExpensePage();
                            },
                            transitionsBuilder: (context, animation, secondaryAnimation, child) {
                              return SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(0, 1),
                                  end: Offset.zero,
                                ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
                                child: child,
                              );
                            },
                            transitionDuration: const Duration(milliseconds: 350),
                          ),
                        );
                        // Recharger les transactions après ajout
                        if (result == true && context.mounted) {
                          Provider.of<TransactionProvider>(context, listen: false).chargerTransactions();
                        }
                      },
                    ),
                    _ActionButton(
                      color: const Color(0xFF00e676),
                      icon: Icons.account_balance_wallet,
                      label: "Revenu",
                      onTap: () async {
                        Navigator.of(context).pop();
                        final result = await Navigator.of(context).push(
                          PageRouteBuilder(
                            pageBuilder: (context, animation, secondaryAnimation) {
                              return const AddIncomePage();
                            },
                            transitionsBuilder: (context, animation, secondaryAnimation, child) {
                              return SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(0, 1),
                                  end: Offset.zero,
                                ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
                                child: child,
                              );
                            },
                            transitionDuration: const Duration(milliseconds: 350),
                          ),
                        );
                        // Recharger les transactions après ajout
                        if (result == true && context.mounted) {
                          Provider.of<TransactionProvider>(context, listen: false).chargerTransactions();
                        }
                      },
                    ),
                    _ActionButton(
                      color: const Color(0xFFa855f7),
                      icon: Icons.sync_alt,
                      label: "Transfert",
                      onTap: () {
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Ajout de transfert bientot disponible'),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              // Close button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white.withValues(alpha:0.05),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(40)),
                    elevation: 0,
                    side: const BorderSide(color: Colors.white10),
                    minimumSize: const Size.fromHeight(56),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text("Fermer", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
        // Close button icon at bottom
        Positioned(
          bottom: 40,
          child: Container(
            height: 64,
            width: 64,
            decoration: BoxDecoration(
              color: const Color(0xFF0d59f2),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0d59f2).withValues(alpha:0.4),
                  blurRadius: 24,
                ),
              ],
            ),
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white, size: 32),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final Color color;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionButton({
    required this.color,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            height: 64,
            width: 64,
            decoration: BoxDecoration(
              color: color.withValues(alpha:0.20),
              border: Border.all(color: color.withValues(alpha:0.40)),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha:0.2),
                  blurRadius: 20,
                ),
              ],
            ),
            child: Icon(icon, color: color, size: 32),
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500, fontSize: 14)),
      ],
    );
  }
}



import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'select_income_category_page.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notification_provider.dart';
import '../../utils/currency_helper.dart';
import '../../utils/localization_helper.dart';

class AddIncomePage extends StatefulWidget {
  const AddIncomePage({super.key});

  @override
  State<AddIncomePage> createState() => _AddIncomePageState();
}

class _AddIncomePageState extends State<AddIncomePage> {
  final TextEditingController _montantController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  String selectedCategory = "Salaire";
  String? selectedCategoryId;
  bool isRecurring = true;
  DateTime selectedDate = DateTime.now();
  String note = "";
  List<dynamic> apiCategories = [];

  IconData _getIconFromEmoji(String emoji) {
    final normalized = emoji.trim().toLowerCase();
    switch (normalized) {
      case '💰':
        return Icons.monetization_on;
      case '💼':
        return Icons.work;
      case '📈':
        return Icons.trending_up;
      case '🎁':
        return Icons.card_giftcard;
      case '💻':
        return Icons.laptop;
      case '💵':
        return Icons.payments;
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
      default:
        return Icons.attach_money;
    }
  }

  String _normalizeText(String value) {
    final lower = value.toLowerCase().trim();
    return lower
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

  String _canonicalIncomeCategoryName(String value) {
    final normalized = _normalizeText(value);

    if (normalized.contains('salaire') || normalized.contains('prime')) {
      return 'salaire';
    }
    if (normalized.contains('bonus')) {
      return 'bonus';
    }
    if (normalized.contains('freelance')) {
      return 'freelance';
    }
    if (normalized.contains('business') || normalized.contains('vente') || normalized.contains('location') || normalized.contains('entreprise')) {
      return 'business';
    }
    if (normalized.contains('invest') || normalized.contains('interet') || normalized.contains('dividend')) {
      return 'investissement';
    }
    if (normalized.contains('cadeau') || normalized.contains('gift')) {
      return 'cadeau';
    }
    if (normalized.contains('rembours') || normalized.contains('social') || normalized.contains('autre')) {
      return 'autre';
    }

    return normalized;
  }

  String? _findIncomeCategoryIdByName(String uiCategoryName) {
    if (apiCategories.isEmpty) return null;

    final normalizedTarget = _normalizeText(uiCategoryName);
    final target = _canonicalIncomeCategoryName(uiCategoryName);

    dynamic match;

    // 1) Match exact sur le nom de catégorie
    for (final cat in apiCategories) {
      final nom = (cat['nom'] ?? '').toString();
      if (nom.isEmpty) continue;
      if (_normalizeText(nom) == normalizedTarget) {
        match = cat;
        break;
      }
    }

    // 2) Match partiel sur le nom
    if (match == null) {
      for (final cat in apiCategories) {
        final nom = (cat['nom'] ?? '').toString();
        if (nom.isEmpty) continue;

        final candidate = _normalizeText(nom);
        if (candidate.contains(normalizedTarget) || normalizedTarget.contains(candidate)) {
          match = cat;
          break;
        }
      }
    }

    // 3) Match canonique (synonymes)
    for (final cat in apiCategories) {
      if (match != null) break;
      final nom = (cat['nom'] ?? '').toString();
      if (nom.isEmpty) continue;

      final candidate = _canonicalIncomeCategoryName(nom);
      if (candidate == target) {
        match = cat;
        break;
      }
    }

    // Fallback sécurisé: catégorie revenu "Autre" au lieu de forcer "Salaire"
    match ??= apiCategories.cast<dynamic>().firstWhere(
      (cat) => _canonicalIncomeCategoryName((cat?['nom'] ?? '').toString()) == 'autre',
      orElse: () => null,
    );

    return (match != null ? match['_id'] : null) as String?;
  }

  Future<void> _chargerCategories() async {
    final transactionProvider = context.read<TransactionProvider>();
    await transactionProvider.chargerCategories(type: 'revenu');

    setState(() {
      apiCategories = transactionProvider.categories;
      if (apiCategories.isNotEmpty) {
        selectedCategoryId = _findIncomeCategoryIdByName(selectedCategory) ?? apiCategories[0]['_id'];
        final selectedApiCategory = apiCategories.firstWhere(
          (cat) => cat['_id'] == selectedCategoryId,
          orElse: () => apiCategories[0],
        );
        selectedCategory = selectedApiCategory['nom'] ?? selectedCategory;
      }
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _chargerCategories();
    });
  }

  @override
  void dispose() {
    _montantController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    final months = ['Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Jun', 'Jul', 'Aoû', 'Sep', 'Oct', 'Nov', 'Déc'];
    final days = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];
    return "${days[date.weekday - 1]}, ${date.day} ${months[date.month - 1]}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101622),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white, size: 28),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  Consumer<AuthProvider>(
                    builder: (context, authProvider, _) {
                      final langue = authProvider.utilisateur?['langue'] ?? 'fr';
                      return Text(
                        LocalizationHelper.t('ajouter_revenu', langue),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Colors.white,
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            // Amount Input
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              child: Column(
                children: [
                  Consumer<AuthProvider>(
                    builder: (context, authProvider, _) {
                      final langue = authProvider.utilisateur?['langue'] ?? 'fr';
                      return Text(
                        LocalizationHelper.t('montant', langue).toUpperCase(),
                        style: const TextStyle(
                          color: Color(0xFF90a4cb),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.2,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Flexible(
                        child: IntrinsicWidth(
                          child: TextField(
                            controller: _montantController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            textAlign: TextAlign.center,
                            autofocus: true,
                            style: const TextStyle(
                              fontSize: 56,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: '0.00',
                              hintStyle: TextStyle(
                                fontSize: 56,
                                fontWeight: FontWeight.bold,
                                color: Colors.white.withValues(alpha: 0.3),
                              ),
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Consumer<AuthProvider>(
                        builder: (context, authProvider, _) {
                          final devise = authProvider.utilisateur?['devise'] ?? 'XOF';
                          return Text(
                            CurrencyHelper.getSymbol(devise),
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF00e676),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Category Section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'CATÉGORIE',
                          style: TextStyle(
                            color: Color(0xFF90a4cb),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.2,
                          ),
                        ),
                        TextButton(
                          onPressed: () async {
                            final result = await Navigator.of(context).push(
                              PageRouteBuilder(
                                pageBuilder: (context, animation, secondaryAnimation) {
                                  return SelectIncomeCategoryPage(
                                    initialCategory: selectedCategory,
                                    categories: apiCategories,
                                    selectedCategoryId: selectedCategoryId,
                                  );
                                },
                                transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                  return SlideTransition(
                                    position: Tween<Offset>(
                                      begin: const Offset(1, 0),
                                      end: Offset.zero,
                                    ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
                                    child: child,
                                  );
                                },
                                transitionDuration: const Duration(milliseconds: 350),
                              ),
                            );
                            if (result != null) {
                              if (result is Map) {
                                setState(() {
                                  selectedCategory = (result['name'] ?? selectedCategory).toString();
                                  selectedCategoryId = result['id']?.toString();
                                });
                              }
                            }
                          },
                          child: const Text(
                            'Voir tout',
                            style: TextStyle(
                              color: Color(0xFF00e676),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 1.5,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: apiCategories.length,
                      itemBuilder: (context, index) {
                        final category = apiCategories[index] as Map<String, dynamic>;
                        final categoryId = category['_id']?.toString();
                        final categoryName = (category['nom'] ?? 'Autre').toString();
                        final emojiIcon = (category['icone'] ?? '💰').toString();
                        final isSelected = selectedCategoryId == categoryId;
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedCategory = categoryName;
                              selectedCategoryId = categoryId;
                            });
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isSelected ? const Color(0xFF00e676) : Colors.white10,
                                width: 2,
                              ),
                              color: isSelected ? const Color(0xFF00e676).withValues(alpha: 0.1) : const Color(0xFF182234),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: const Color(0xFF00e676).withValues(alpha: 0.3),
                                        blurRadius: 12,
                                      ),
                                    ]
                                  : [],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    color: isSelected ? const Color(0xFF00e676) : const Color(0xFF2a3f5f),
                                  ),
                                  child: Icon(
                                    _getIconFromEmoji(emojiIcon),
                                    color: isSelected ? Colors.white : const Color(0xFF64748b),
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  categoryName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 32),
                    // Details Section
                    const Text(
                      'DÉTAILS',
                      style: TextStyle(
                        color: Color(0xFF90a4cb),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Date Field
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white10),
                        color: const Color(0xFF182234),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.calendar_today, color: Color(0xFF64748b), size: 20),
                              const SizedBox(width: 12),
                              const Text(
                                'Date',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                          GestureDetector(
                            onTap: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: selectedDate,
                                firstDate: DateTime(2000),
                                lastDate: DateTime(2100),
                                builder: (context, child) {
                                  return Theme(
                                    data: ThemeData.dark(),
                                    child: child!,
                                  );
                                },
                              );
                              if (picked != null) {
                                setState(() => selectedDate = picked);
                              }
                            },
                            child: Text(
                              _formatDate(selectedDate),
                              style: const TextStyle(
                                color: Color(0xFF00e676),
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Note Field
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white10),
                        color: const Color(0xFF182234),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      child: Row(
                        children: [
                          const Icon(Icons.notes, color: Color(0xFF64748b), size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              onChanged: (value) => setState(() => note = value),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w500,
                                fontSize: 14,
                              ),
                              decoration: const InputDecoration(
                                hintText: 'Ajouter une note...',
                                hintStyle: TextStyle(
                                  color: Color(0xFF64748b),
                                  fontSize: 14,
                                ),
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Recurring Toggle
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white10),
                        color: const Color(0xFF182234),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.repeat, color: Color(0xFF64748b), size: 20),
                              const SizedBox(width: 12),
                              const Text(
                                'Revenu récurrent',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                          Switch(
                            value: isRecurring,
                            onChanged: (value) => setState(() => isRecurring = value),
                            activeThumbColor: const Color(0xFF00e676),
                            activeTrackColor: const Color(0xFF00e676).withValues(alpha: 0.3),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
            // Confirm Button
            Padding(
              padding: const EdgeInsets.all(16),
              child: Consumer<TransactionProvider>(
                builder: (context, transactionProvider, child) {
                  return ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00e676),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      elevation: 8,
                      shadowColor: const Color(0xFF00e676).withValues(alpha: 0.3),
                      minimumSize: const Size.fromHeight(56),
                    ),
                    onPressed: transactionProvider.chargement ? null : () async {
                      final montant = double.tryParse(_montantController.text.replaceAll(',', '.'));
                      
                      if (montant == null || montant <= 0) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Veuillez entrer un montant valide'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }

                      // Utiliser uniquement l'ID de la catégorie réellement sélectionnée
                      final categorieId = selectedCategoryId;

                      if (categorieId == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Veuillez sélectionner une catégorie de revenu valide'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }

                      final succes = await transactionProvider.creerTransaction(
                        type: 'revenu',
                        montant: montant,
                        categorieId: categorieId,
                        description: note.isEmpty ? selectedCategory : note,
                        date: selectedDate,
                        recurrente: isRecurring,
                      );

                      if (succes && context.mounted) {
                        // Rafraîchir le dashboard
                        context.read<DashboardProvider>().rafraichir();

                        final nouvelleNotif = transactionProvider.derniereNotificationCreee;
                        if (nouvelleNotif != null) {
                          context.read<NotificationProvider>().ajouterNotificationLocale(nouvelleNotif);
                        } else {
                          context.read<NotificationProvider>().chargerNotifications();
                        }
                        
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Revenu ajouté avec succès'),
                            backgroundColor: Colors.green,
                          ),
                        );
                        Navigator.of(context).pop(true); // Retourner true pour indiquer le succès
                      } else if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(transactionProvider.erreur ?? 'Erreur lors de l\'ajout'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                    child: transactionProvider.chargement
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Confirmer',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.white,
                            ),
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
}



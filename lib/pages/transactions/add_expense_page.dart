import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notification_provider.dart';
import '../../utils/currency_helper.dart';
import '../../utils/localization_helper.dart';
import 'select_category_page.dart';

class AddExpensePage extends StatefulWidget {
  const AddExpensePage({super.key});

  @override
  State<AddExpensePage> createState() => _AddExpensePageState();
}

class _AddExpensePageState extends State<AddExpensePage> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  String? selectedCategoryId;
  String selectedCategory = "Nourriture";
  bool isRecurring = true;
  DateTime selectedDate = DateTime.now();
  List<dynamic> apiCategories = [];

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

  String _canonicalCategoryName(String value) {
    final normalized = _normalizeText(value);

    if (normalized.contains('nourrit') || normalized.contains('aliment') || normalized.contains('course')) {
      return 'alimentation';
    }
    if (normalized.contains('transport') || normalized.contains('deplacement') || normalized.contains('carburant')) {
      return 'transport';
    }
    if (normalized.contains('shop') || normalized.contains('achat') || normalized.contains('boutique')) {
      return 'shopping';
    }
    if (normalized.contains('sante') || normalized.contains('medical') || normalized.contains('medec')) {
      return 'sante';
    }
    if (normalized.contains('loisir') || normalized.contains('divert')) {
      return 'loisir';
    }
    if (normalized.contains('education') || normalized.contains('etude') || normalized.contains('scolar')) {
      return 'education';
    }
    if (normalized.contains('voyage') || normalized.contains('vacance')) {
      return 'voyage';
    }
    if (normalized.contains('loyer') || normalized.contains('logement') || normalized.contains('maison')) {
      return 'logement';
    }

    return normalized;
  }

  String? _findCategoryIdByName(String uiCategoryName) {
    if (apiCategories.isEmpty) return null;

    final target = _canonicalCategoryName(uiCategoryName);

    dynamic match;

    for (final cat in apiCategories) {
      final nom = (cat['nom'] ?? '').toString();
      if (nom.isEmpty) continue;

      final candidate = _canonicalCategoryName(nom);
      if (candidate == target) {
        match = cat;
        break;
      }
    }

    if (match == null) {
      for (final cat in apiCategories) {
        final nom = (cat['nom'] ?? '').toString();
        if (nom.isEmpty) continue;

        final candidate = _normalizeText(nom);
        final normalizedTarget = _normalizeText(uiCategoryName);
        if (candidate == normalizedTarget ||
            candidate.contains(normalizedTarget) ||
            normalizedTarget.contains(candidate)) {
          match = cat;
          break;
        }
      }
    }

    return (match != null ? match['_id'] : null) as String?;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _chargerCategories();
    });
  }

  Future<void> _chargerCategories() async {
    final transactionProvider = context.read<TransactionProvider>();
    await transactionProvider.chargerCategories(type: 'depense');
    setState(() {
      apiCategories = transactionProvider.categories;
      if (apiCategories.isNotEmpty) {
        selectedCategoryId = _findCategoryIdByName(selectedCategory) ?? apiCategories[0]['_id'];
        final selectedApiCategory = apiCategories.firstWhere(
          (cat) => cat['_id'] == selectedCategoryId,
          orElse: () => apiCategories[0],
        );
        selectedCategory = selectedApiCategory['nom'] ?? selectedCategory;
      }
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  final List<Map<String, dynamic>> categories = [
    {'name': 'Nourriture', 'icon': Icons.restaurant, 'color': const Color(0xFF0d59f2)},
    {'name': 'Transport', 'icon': Icons.directions_car, 'color': const Color(0xFF64748b)},
    {'name': 'Shopping', 'icon': Icons.shopping_bag, 'color': const Color(0xFF64748b)},
    {'name': 'Santé', 'icon': Icons.health_and_safety, 'color': const Color(0xFF64748b)},
  ];

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    if (date.year == now.year && date.month == now.month && date.day == now.day) {
      return "Aujourd'hui, ${date.day} ${_getMonthName(date.month)}";
    }
    return "${_getDayName(date.weekday)}, ${date.day} ${_getMonthName(date.month)}";
  }

  String _getMonthName(int month) {
    const months = ['Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Juin', 'Juil', 'Août', 'Sep', 'Oct', 'Nov', 'Déc'];
    return months[month - 1];
  }

  String _getDayName(int day) {
    const days = ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche'];
    return days[day - 1];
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
                        LocalizationHelper.t('ajouter_depense', langue),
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
                            controller: _amountController,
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
                              color: Color(0xFF0d59f2),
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
                                  return SelectCategoryPage(selectedCategory: selectedCategory);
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
                              setState(() {
                                selectedCategory = result;
                                selectedCategoryId = _findCategoryIdByName(result);
                              });
                            }
                          },
                          child: const Text(
                            'Voir tout',
                            style: TextStyle(
                              color: Color(0xFF0d59f2),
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
                      itemCount: categories.length,
                      itemBuilder: (context, index) {
                        final category = categories[index];
                        final isSelected = selectedCategory == category['name'];
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedCategory = category['name'];
                              selectedCategoryId = _findCategoryIdByName(category['name']);
                            });
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isSelected ? const Color(0xFF0d59f2) : Colors.white10,
                                width: 2,
                              ),
                              color: isSelected ? const Color(0xFF0d59f2).withValues(alpha: 0.1) : const Color(0xFF182234),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: const Color(0xFF0d59f2).withValues(alpha: 0.3),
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
                                    color: isSelected ? const Color(0xFF0d59f2) : const Color(0xFF2a3f5f),
                                  ),
                                  child: Icon(
                                    category['icon'],
                                    color: isSelected ? Colors.white : const Color(0xFF64748b),
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  category['name'],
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
                                color: Color(0xFF0d59f2),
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
                              controller: _noteController,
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
                                'Dépense récurrente',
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
                            activeThumbColor: const Color(0xFF0d59f2),
                            activeTrackColor: const Color(0xFF0d59f2).withValues(alpha: 0.3),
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
                      backgroundColor: const Color(0xFF0d59f2),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      elevation: 8,
                      shadowColor: const Color(0xFF0d59f2).withValues(alpha: 0.3),
                      minimumSize: const Size.fromHeight(56),
                    ),
                    onPressed: transactionProvider.chargement ? null : () async {
                      if (selectedCategoryId == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Veuillez sélectionner une catégorie'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }

                      final montant = double.tryParse(_amountController.text);
                      if (montant == null || montant <= 0) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Veuillez entrer un montant valide'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }

                      final succes = await transactionProvider.creerTransaction(
                        type: 'depense',
                        montant: montant,
                        categorieId: selectedCategoryId!,
                        description: _noteController.text.isEmpty ? 'Dépense' : _noteController.text,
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
                            content: Text('Dépense ajoutée avec succès'),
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



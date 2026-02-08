import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gestion_financier_mobile/pages/stats/category_ranking_page.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/currency_helper.dart';
import '../../utils/localization_helper.dart';
import 'dart:math' as math;

class StatsPage extends StatefulWidget {
  const StatsPage({super.key});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> with TickerProviderStateMixin {
  String _period = 'Mois';
  late AnimationController _barController;
  late AnimationController _donutController;
  late AnimationController _transitionController;
  int? _selectedBarIndex;

  Map<String, Map<String, dynamic>> _getPeriodData(BuildContext context) {
    final dashboardProvider = Provider.of<DashboardProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final transactions = dashboardProvider.transactions ?? [];
    final devise = authProvider.utilisateur?['devise'] ?? 'XOF';
    final langue = authProvider.utilisateur?['langue'] ?? 'fr';

    // Calculer les données pour la semaine
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    
    List<double> weekRevenus = List.filled(7, 0.0);
    List<double> weekDepenses = List.filled(7, 0.0);
    double maxWeekAmount = 1.0;
    
    for (var transaction in transactions) {
      final date = DateTime.parse(transaction['date']);
      final amount = (transaction['montant'] as num).toDouble();
      final isRevenu = transaction['type'] == 'revenu';
      
      // Calcul pour la semaine
      if (date.isAfter(startOfWeek.subtract(const Duration(days: 1)))) {
        final dayIndex = date.weekday - 1;
        if (dayIndex >= 0 && dayIndex < 7) {
          if (isRevenu) {
            weekRevenus[dayIndex] += amount;
          } else {
            weekDepenses[dayIndex] += amount;
          }
          maxWeekAmount = math.max(maxWeekAmount, math.max(weekRevenus[dayIndex], weekDepenses[dayIndex]));
        }
      }
    }
    
    // Normaliser les valeurs pour la semaine
    final normalizedWeekRevenus = weekRevenus.map((v) => v / maxWeekAmount).toList();
    final normalizedWeekDepenses = weekDepenses.map((v) => v / maxWeekAmount).toList();
    
    // Calculer le total de la semaine
    final weekTotal = weekRevenus.reduce((a, b) => a + b) - weekDepenses.reduce((a, b) => a + b);
    
    // Calculer les données pour le mois (par semaine)
    final startOfMonth = DateTime(now.year, now.month, 1);
    List<double> monthRevenus = List.filled(4, 0.0);
    List<double> monthDepenses = List.filled(4, 0.0);
    double maxMonthAmount = 1.0;
    
    for (var transaction in transactions) {
      final date = DateTime.parse(transaction['date']);
      final amount = (transaction['montant'] as num).toDouble();
      final isRevenu = transaction['type'] == 'revenu';
      
      if (date.isAfter(startOfMonth.subtract(const Duration(days: 1)))) {
        final weekIndex = ((date.day - 1) / 7).floor();
        if (weekIndex >= 0 && weekIndex < 4) {
          if (isRevenu) {
            monthRevenus[weekIndex] += amount;
          } else {
            monthDepenses[weekIndex] += amount;
          }
          maxMonthAmount = math.max(maxMonthAmount, math.max(monthRevenus[weekIndex], monthDepenses[weekIndex]));
        }
      }
    }
    
    final normalizedMonthRevenus = monthRevenus.map((v) => v / maxMonthAmount).toList();
    final normalizedMonthDepenses = monthDepenses.map((v) => v / maxMonthAmount).toList();
    final monthTotal = monthRevenus.reduce((a, b) => a + b) - monthDepenses.reduce((a, b) => a + b);
    
    // Calculer les données pour l'année (par trimestre)
    final startOfYear = DateTime(now.year, 1, 1);
    List<double> yearRevenus = List.filled(4, 0.0);
    List<double> yearDepenses = List.filled(4, 0.0);
    double maxYearAmount = 1.0;
    
    for (var transaction in transactions) {
      final date = DateTime.parse(transaction['date']);
      final amount = (transaction['montant'] as num).toDouble();
      final isRevenu = transaction['type'] == 'revenu';
      
      if (date.year == now.year) {
        final quarterIndex = ((date.month - 1) / 3).floor();
        if (quarterIndex >= 0 && quarterIndex < 4) {
          if (isRevenu) {
            yearRevenus[quarterIndex] += amount;
          } else {
            yearDepenses[quarterIndex] += amount;
          }
          maxYearAmount = math.max(maxYearAmount, math.max(yearRevenus[quarterIndex], yearDepenses[quarterIndex]));
        }
      }
    }
    
    final normalizedYearRevenus = yearRevenus.map((v) => v / maxYearAmount).toList();
    final normalizedYearDepenses = yearDepenses.map((v) => v / maxYearAmount).toList();
    final yearTotal = yearRevenus.reduce((a, b) => a + b) - yearDepenses.reduce((a, b) => a + b);

    // Calcul des tendances
    final lastWeek = now.subtract(const Duration(days: 7));
    final lastMonth = DateTime(now.year, now.month - 1, now.day);
    final lastYear = DateTime(now.year - 1, now.month, now.day);

    double currentWeekTotal = 0.0;
    double previousWeekTotal = 0.0;
    double currentMonthTotal = 0.0;
    double previousMonthTotal = 0.0;
    double currentYearTotal = 0.0;
    double previousYearTotal = 0.0;

    for (var transaction in transactions) {
      final date = DateTime.parse(transaction['date']);
      final amount = (transaction['montant'] as num).toDouble();
      final balance = transaction['type'] == 'revenu' ? amount : -amount;

      // Semaine actuelle vs semaine dernière
      if (date.isAfter(startOfWeek) && date.isBefore(now.add(const Duration(days: 1)))) {
        currentWeekTotal += balance;
      } else if (date.isAfter(startOfWeek.subtract(const Duration(days: 7))) && date.isBefore(startOfWeek)) {
        previousWeekTotal += balance;
      }

      // Mois actuel vs mois précédent
      if (date.month == now.month && date.year == now.year) {
        currentMonthTotal += balance;
      } else if (date.month == lastMonth.month && date.year == lastMonth.year) {
        previousMonthTotal += balance;
      }

      // Année actuelle vs année précédente
      if (date.year == now.year) {
        currentYearTotal += balance;
      } else if (date.year == lastYear.year) {
        previousYearTotal += balance;
      }
    }

    String calculateTrend(double current, double previous) {
      if (previous == 0) return current > 0 ? '+∞%' : '0%';
      final percent = ((current - previous) / previous.abs()) * 100;
      final sign = percent >= 0 ? '+' : '';
      return '$sign${percent.toStringAsFixed(1)}%';
    }

    return {
      'Semaine': {
        'labels': ['LUN', 'MAR', 'MER', 'JEU', 'VEN', 'SAM', 'DIM'],
        'revenus': normalizedWeekRevenus,
        'depenses': normalizedWeekDepenses,
        'total': CurrencyHelper.formatAmountWithSign(weekTotal, devise, isExpense: false),
        'trend': calculateTrend(currentWeekTotal, previousWeekTotal),
        'comparison': 'vs semaine dernière',
      },
      'Mois': {
        'labels': ['SEM 01', 'SEM 02', 'SEM 03', 'SEM 04'],
        'revenus': normalizedMonthRevenus,
        'depenses': normalizedMonthDepenses,
        'total': CurrencyHelper.formatAmountWithSign(monthTotal, devise, isExpense: false),
        'trend': calculateTrend(currentMonthTotal, previousMonthTotal),
        'comparison': 'vs mois dernier',
      },
      'Année': {
        'labels': ['T1', 'T2', 'T3', 'T4'],
        'revenus': normalizedYearRevenus,
        'depenses': normalizedYearDepenses,
        'total': CurrencyHelper.formatAmountWithSign(yearTotal, devise, isExpense: false),
        'trend': calculateTrend(currentYearTotal, previousYearTotal),
        'comparison': 'vs année dernière',
      },
    };
  }

  List<Map<String, dynamic>> _getCategoryBreakdown(BuildContext context) {
    final dashboardProvider = Provider.of<DashboardProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final transactions = dashboardProvider.transactions ?? [];
    final devise = authProvider.utilisateur?['devise'] ?? 'XOF';

    // Calculer les dépenses par catégorie
    Map<String, double> categoryTotals = {};
    Map<String, int> categoryCount = {};
    double totalDepenses = 0.0;

    for (var transaction in transactions) {
      if (transaction['type'] == 'depense') {
        // Extraire le nom de la catégorie correctement
        String categorieName = 'Autres';
        if (transaction['categorie'] != null) {
          if (transaction['categorie'] is Map) {
            categorieName = transaction['categorie']['nom'] ?? 'Autres';
          } else {
            categorieName = transaction['categorie'].toString();
          }
        }
        
        final montant = (transaction['montant'] as num).toDouble();
        categoryTotals[categorieName] = (categoryTotals[categorieName] ?? 0.0) + montant;
        categoryCount[categorieName] = (categoryCount[categorieName] ?? 0) + 1;
        totalDepenses += montant;
      }
    }

    // Convertir en liste et trier par montant décroissant
    List<Map<String, dynamic>> categories = [];
    categoryTotals.forEach((key, value) {
      final percent = totalDepenses > 0 ? (value / totalDepenses * 100) : 0.0;
      final count = categoryCount[key] ?? 0;
      categories.add({
        'name': key,
        'amount': value,
        'percent': percent.round(),
        'count': count,
        'formattedAmount': CurrencyHelper.formatAmount(value, devise),
      });
    });

    categories.sort((a, b) => (b['amount'] as double).compareTo(a['amount'] as double));
    return categories;
  }

  String _getSmartInsight(BuildContext context) {
    final dashboardProvider = Provider.of<DashboardProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final transactions = dashboardProvider.transactions ?? [];
    final devise = authProvider.utilisateur?['devise'] ?? 'XOF';

    if (transactions.isEmpty) {
      return "Commencez à ajouter des transactions pour obtenir des insights personnalisés.";
    }

    final now = DateTime.now();
    final currentMonth = now.month;
    final lastMonth = currentMonth == 1 ? 12 : currentMonth - 1;
    final currentYear = currentMonth == 1 ? now.year - 1 : now.year;

    // Calculer les dépenses par catégorie pour ce mois et le mois dernier
    Map<String, double> currentMonthExpenses = {};
    Map<String, double> lastMonthExpenses = {};

    for (var transaction in transactions) {
      if (transaction['type'] == 'depense') {
        final date = DateTime.parse(transaction['date']);
        
        // Extraire le nom de la catégorie correctement
        String categorieName = 'Autres';
        if (transaction['categorie'] != null) {
          if (transaction['categorie'] is Map) {
            categorieName = transaction['categorie']['nom'] ?? 'Autres';
          } else {
            categorieName = transaction['categorie'].toString();
          }
        }
        
        final montant = (transaction['montant'] as num).toDouble();

        if (date.month == currentMonth && date.year == now.year) {
          currentMonthExpenses[categorieName] = (currentMonthExpenses[categorieName] ?? 0.0) + montant;
        } else if (date.month == lastMonth && date.year == currentYear) {
          lastMonthExpenses[categorieName] = (lastMonthExpenses[categorieName] ?? 0.0) + montant;
        }
      }
    }

    // Trouver la catégorie avec le plus grand changement
    String? bestCategory;
    double bestPercentChange = 0.0;
    double bestSavings = 0.0;

    for (var category in currentMonthExpenses.keys) {
      final current = currentMonthExpenses[category] ?? 0.0;
      final previous = lastMonthExpenses[category] ?? 0.0;

      if (previous > 0) {
        final percentChange = ((previous - current) / previous) * 100;
        final savings = previous - current;

        if (percentChange > bestPercentChange && percentChange > 5) {
          bestPercentChange = percentChange;
          bestSavings = savings;
          bestCategory = category;
        }
      }
    }

    // Vérifier aussi les augmentations significatives
    for (var category in currentMonthExpenses.keys) {
      final current = currentMonthExpenses[category] ?? 0.0;
      final previous = lastMonthExpenses[category] ?? 0.0;

      if (previous > 0) {
        final percentChange = ((current - previous) / previous) * 100;
        
        if (percentChange > 20 && bestCategory == null) {
          final increase = current - previous;
          return "Attention : vos dépenses en $category ont augmenté de ${percentChange.toStringAsFixed(0)}% ce mois-ci (+${CurrencyHelper.formatAmount(increase, devise)}).";
        }
      }
    }

    if (bestCategory != null && bestSavings > 0) {
      return "Vous avez dépensé ${bestPercentChange.toStringAsFixed(0)}% de moins en $bestCategory ce mois-ci. Cela vous a permis d'économiser ${CurrencyHelper.formatAmount(bestSavings, devise)} supplémentaires.";
    }

    // Insight par défaut si aucun changement significatif
    final totalCurrentMonth = currentMonthExpenses.values.fold<double>(0.0, (sum, v) => sum + v);
    final totalLastMonth = lastMonthExpenses.values.fold<double>(0.0, (sum, v) => sum + v);

    if (totalLastMonth > 0) {
      final percentChange = ((totalLastMonth - totalCurrentMonth) / totalLastMonth) * 100;
      if (percentChange > 0) {
        return "Félicitations ! Vous avez réduit vos dépenses totales de ${percentChange.toStringAsFixed(1)}% ce mois-ci.";
      } else if (percentChange < -5) {
        return "Vos dépenses ont augmenté de ${(-percentChange).toStringAsFixed(1)}% ce mois-ci. Pensez à revoir votre budget.";
      }
    }

    return "Continuez à suivre vos dépenses pour mieux gérer votre budget.";
  }

  Color _getCategoryColorByIndex(int index) {
    final colors = [
      const Color(0xFF0d59f2),
      const Color(0xFFA855F7),
      const Color(0xFF10b981),
      const Color(0xFFF59E0B),
      const Color(0xFFF43F5E),
      const Color(0xFF38BDF8),
    ];
    return colors[index % colors.length];
  }

  IconData _getCategoryIconByName(String name) {
    final nameLower = name.toLowerCase();
    if (nameLower.contains('logement') || nameLower.contains('loyer')) return Icons.home;
    if (nameLower.contains('aliment') || nameLower.contains('nourriture')) return Icons.restaurant;
    if (nameLower.contains('transport')) return Icons.directions_car;
    if (nameLower.contains('loisir') || nameLower.contains('shopping')) return Icons.shopping_bag;
    if (nameLower.contains('santé')) return Icons.medical_services;
    if (nameLower.contains('éducation')) return Icons.school;
    return Icons.category;
  }

  @override
  void initState() {
    super.initState();
    _barController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
    _donutController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();
    _transitionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
  }

  @override
  void dispose() {
    _barController.dispose();
    _donutController.dispose();
    _transitionController.dispose();
    super.dispose();
  }

  void _changePeriod(String newPeriod) {
    if (_period == newPeriod) return;
    
    setState(() {
      _selectedBarIndex = null;
    });
    
    _transitionController.forward(from: 0).then((_) {
      setState(() {
        _period = newPeriod;
      });
      _barController.forward(from: 0);
      _donutController.forward(from: 0);
      _transitionController.reverse();
    });
  }

  @override
  Widget build(BuildContext context) {
    final dashboardProvider = Provider.of<DashboardProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final devise = authProvider.utilisateur?['devise'] ?? 'XOF';
    final langue = authProvider.utilisateur?['langue'] ?? 'fr';
    
    return Scaffold(
      backgroundColor: const Color(0xFF101622),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Navigation Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 8, 0, 0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    Expanded(
                      child: Text(
                        LocalizationHelper.t('statistiques', langue),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'Space Grotesk',
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.share, color: Colors.white),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
              // Period Selector
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _PeriodButton(
                      label: 'Semaine',
                      selected: _period == 'Semaine',
                      onTap: () => _changePeriod('Semaine'),
                    ),
                    _PeriodButton(
                      label: 'Mois',
                      selected: _period == 'Mois',
                      onTap: () => _changePeriod('Mois'),
                    ),
                    _PeriodButton(
                      label: 'Année',
                      selected: _period == 'Année',
                      onTap: () => _changePeriod('Année'),
                    ),
                  ],
                ),
              ),
              // Revenus vs Dépenses
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${LocalizationHelper.t('revenus', langue)} vs ${LocalizationHelper.t('depenses', langue)}',
                          style: const TextStyle(
                            color: Color(0xFF90a4cb),
                            fontFamily: 'Space Grotesk',
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          child: Text(
                            _getPeriodData(context)[_period]!['total'] as String,
                            key: ValueKey(_period),
                            style: const TextStyle(
                              fontFamily: 'Space Grotesk',
                              fontWeight: FontWeight.bold,
                              fontSize: 28,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          child: Row(
                            key: ValueKey('trend_$_period'),
                            children: [
                              const Icon(Icons.trending_up, color: Color(0xFF0bda5e), size: 16),
                              const SizedBox(width: 4),
                              Text(
                                '${_getPeriodData(context)[_period]!['trend']} ${_getPeriodData(context)[_period]!['comparison']}',
                                style: const TextStyle(
                                  color: Color(0xFF0bda5e),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  fontFamily: 'Space Grotesk',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        _LegendDot(color: const Color(0xFF0d59f2), label: LocalizationHelper.t('revenu', langue)),
                        const SizedBox(width: 12),
                        _LegendDot(color: const Color(0xFFA855F7), label: LocalizationHelper.t('depense', langue)),
                      ],
                    ),
                  ],
                ),
              ),
              // Bar Chart
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: SizedBox(
                  height: 180,
                  child: AnimatedBuilder(
                    animation: Listenable.merge([_barController, _transitionController]),
                    builder: (context, child) {
                      final periodData = _getPeriodData(context);
                      final data = periodData[_period]!;
                      final labels = data['labels'] as List<String>;
                      final revenus = data['revenus'] as List<double>;
                      final depenses = data['depenses'] as List<double>;
                      final opacity = 1.0 - _transitionController.value;
                      
                      return Opacity(
                        opacity: opacity,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: List.generate(labels.length, (i) {
                            final revenu = revenus[i] * _barController.value;
                            final depense = depenses[i] * _barController.value;
                            final isSelected = _selectedBarIndex == i;
                            
                            return Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedBarIndex = isSelected ? null : i;
                                  });
                                },
                                child: MouseRegion(
                                  cursor: SystemMouseCursors.click,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Expanded(
                                        child: Row(
                                          crossAxisAlignment: CrossAxisAlignment.end,
                                          children: [
                                            Expanded(
                                              child: AnimatedContainer(
                                                duration: const Duration(milliseconds: 300),
                                                curve: Curves.easeOutCubic,
                                                margin: const EdgeInsets.symmetric(horizontal: 2),
                                                height: 120 * revenu,
                                                decoration: BoxDecoration(
                                                  gradient: LinearGradient(
                                                    colors: isSelected
                                                        ? [const Color(0xFF0d59f2), const Color(0xFF0d59f2)]
                                                        : [const Color(0xFF0d59f2), const Color(0x330d59f2)],
                                                    begin: Alignment.topCenter,
                                                    end: Alignment.bottomCenter,
                                                  ),
                                                  borderRadius: BorderRadius.circular(6),
                                                  boxShadow: isSelected
                                                      ? [
                                                          BoxShadow(
                                                            color: const Color(0xFF0d59f2).withOpacity(0.5),
                                                            blurRadius: 12,
                                                            spreadRadius: 2,
                                                          )
                                                        ]
                                                      : [],
                                                ),
                                              ),
                                            ),
                                            Expanded(
                                              child: AnimatedContainer(
                                                duration: const Duration(milliseconds: 300),
                                                curve: Curves.easeOutCubic,
                                                margin: const EdgeInsets.symmetric(horizontal: 2),
                                                height: 120 * depense,
                                                decoration: BoxDecoration(
                                                  gradient: LinearGradient(
                                                    colors: isSelected
                                                        ? [const Color(0xFFA855F7), const Color(0xFFA855F7)]
                                                        : [const Color(0xFFA855F7), const Color(0x33A855F7)],
                                                    begin: Alignment.topCenter,
                                                    end: Alignment.bottomCenter,
                                                  ),
                                                  borderRadius: BorderRadius.circular(6),
                                                  boxShadow: isSelected
                                                      ? [
                                                          BoxShadow(
                                                            color: const Color(0xFFA855F7).withOpacity(0.5),
                                                            blurRadius: 12,
                                                            spreadRadius: 2,
                                                          )
                                                        ]
                                                      : [],
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        labels[i],
                                        style: TextStyle(
                                          color: isSelected
                                              ? Colors.white
                                              : const Color(0xFF90a4cb),
                                          fontWeight: isSelected
                                              ? FontWeight.bold
                                              : FontWeight.bold,
                                          fontSize: isSelected ? 12 : 11,
                                          fontFamily: 'Space Grotesk',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      );
                    },
                  ),
                ),
              ),
              // Donut Chart
              Padding(
                padding: const EdgeInsets.only(top: 16, left: 0, right: 0),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF181F2F),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(40),
                      topRight: Radius.circular(40),
                    ),
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 24),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 24),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Répartition des dépenses',
                            style: TextStyle(
                              fontFamily: 'Space Grotesk',
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const SizedBox(width: 16),
                          AnimatedBuilder(
                            animation: _donutController,
                            builder: (context, child) {
                              final categories = _getCategoryBreakdown(context);
                              final segments = categories.map((cat) => _DonutSegment(
                                percent: (cat['percent'] as int).toDouble(),
                                color: _getCategoryColorByIndex(categories.indexOf(cat)),
                              )).toList();
                              
                              return CustomPaint(
                                painter: _DonutChartPainter(_donutController.value, segments: segments),
                                size: const Size(120, 120),
                              );
                            },
                          ),
                          const SizedBox(width: 24),
                          Expanded(
                            child: Consumer<DashboardProvider>(
                              builder: (context, dashboardProvider, child) {
                                final categories = _getCategoryBreakdown(context);
                                if (categories.isEmpty) {
                                  return const Center(
                                    child: Text(
                                      'Aucune dépense',
                                      style: TextStyle(color: Colors.white60),
                                    ),
                                  );
                                }
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: categories.take(4).map((cat) {
                                    final index = categories.indexOf(cat);
                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 8.0),
                                      child: _DonutLegend(
                                        color: _getCategoryColorByIndex(index),
                                        label: cat['name'],
                                        percent: cat['percent'],
                                      ),
                                    );
                                  }).toList(),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                        ],
                      ),
                      const SizedBox(height: 24),
                      // Top Catégories
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Top Catégories',
                              style: TextStyle(
                                fontFamily: 'Space Grotesk',
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: Color(0xFF90a4cb),
                                letterSpacing: 1.2,
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => const CategoryRankingPage(),
                                  ),
                                );
                              },
                              child: const Text(
                                'Voir tout',
                                style: TextStyle(
                                  color: Color(0xFF0d59f2),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  fontFamily: 'Space Grotesk',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Catégories
                      Consumer<DashboardProvider>(
                        builder: (context, dashboardProvider, child) {
                          final categories = _getCategoryBreakdown(context);
                          return Column(
                            children: categories.take(3).map((cat) {
                              final index = categories.indexOf(cat);
                              final transactionCount = cat['count'] ?? 0;
                              
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8.0),
                                child: _CategoryCard(
                                  icon: _getCategoryIconByName(cat['name']),
                                  color: _getCategoryColorByIndex(index),
                                  title: cat['name'],
                                  subtitle: '${cat['name']} • $transactionCount transaction${transactionCount > 1 ? 's' : ''}',
                                  amount: cat['formattedAmount'],
                                  trend: 'Stagnant',
                                  trendColor: const Color(0xFF90a4cb),
                                ),
                              );
                            }).toList(),
                          );
                        },
                      ),
                      const SizedBox(height: 24),
                      // Insight
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF0d59f2), Color(0xFFA855F7)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF0d59f2).withOpacity(0.15),
                                blurRadius: 16,
                              ),
                            ],
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.lightbulb, color: Colors.white, size: 18),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Consumer<DashboardProvider>(
                                  builder: (context, dashboardProvider, child) {
                                    return Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Insight Intelligent',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                            fontFamily: 'Space Grotesk',
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          _getSmartInsight(context),
                                          style: const TextStyle(
                                            color: Colors.white70,
                                            fontSize: 12,
                                            fontFamily: 'Space Grotesk',
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PeriodButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _PeriodButton({required this.label, required this.selected, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          height: 40,
          decoration: BoxDecoration(
            color: selected ? Colors.white : const Color(0xFF1e2638),
            borderRadius: BorderRadius.circular(12),
            boxShadow: selected
                ? [BoxShadow(color: const Color(0xFF0d59f2).withOpacity(0.08), blurRadius: 8)]
                : [],
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: selected ? const Color(0xFF0d59f2) : const Color(0xFF90a4cb),
                fontWeight: FontWeight.bold,
                fontSize: 15,
                fontFamily: 'Space Grotesk',
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.6),
                blurRadius: 8,
              ),
            ],
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
            fontFamily: 'Space Grotesk',
          ),
        ),
      ],
    );
  }
}

class _DonutChartPainter extends CustomPainter {
  final double progress;
  final List<_DonutSegment> segments;
  
  _DonutChartPainter(this.progress, {this.segments = const []});
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;
    
    if (segments.isEmpty) {
      // Cercle gris si pas de données
      final emptyPaint = Paint()
        ..color = const Color(0xFF2D3748)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 13;
      canvas.drawCircle(center, radius, emptyPaint);
    } else {
      // Dessiner les segments
      double start = -math.pi / 2;
      final total = segments.fold<double>(0, (sum, seg) => sum + seg.percent);
      
      for (int i = 0; i < segments.length; i++) {
        final sweep = 2 * math.pi * (segments[i].percent / total) * progress;
        final paint = Paint()
          ..color = segments[i].color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 13
          ..strokeCap = StrokeCap.round;
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: radius),
          start,
          sweep,
          false,
          paint,
        );
        start += 2 * math.pi * (segments[i].percent / total);
      }
    }
    
    // Centre
    final centerPaint = Paint()
      ..color = const Color(0xFF101622)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius - 13 / 2, centerPaint);
  }
  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) => 
      oldDelegate.progress != progress || oldDelegate.segments != segments;
}

class _DonutSegment {
  final double percent;
  final Color color;
  
  const _DonutSegment({required this.percent, required this.color});
}

class _DonutLegend extends StatelessWidget {
  final Color color;
  final String label;
  final int percent;
  const _DonutLegend({required this.color, required this.label, required this.percent});
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 13,
            fontFamily: 'Space Grotesk',
          ),
        ),
        const Spacer(),
        Text(
          '$percent%',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 13,
            fontFamily: 'Space Grotesk',
          ),
        ),
      ],
    );
  }
}

class _CategoryCard extends StatefulWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String amount;
  final String trend;
  final Color trendColor;
  const _CategoryCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.trend,
    required this.trendColor,
  });
  @override
  State<_CategoryCard> createState() => _CategoryCardState();
}

class _CategoryCardState extends State<_CategoryCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _isHovered ? const Color(0xFF242d42) : const Color(0xFF1e2638),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: _isHovered ? widget.color.withOpacity(0.5) : Colors.white12,
            width: _isHovered ? 2 : 1,
          ),
          boxShadow: _isHovered
              ? [
                  BoxShadow(
                    color: widget.color.withOpacity(0.2),
                    blurRadius: 12,
                    spreadRadius: 1,
                  ),
                ]
              : [],
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: widget.color.withOpacity(_isHovered ? 0.2 : 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(widget.icon, color: widget.color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      fontFamily: 'Space Grotesk',
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.subtitle,
                    style: const TextStyle(
                      color: Color(0xFF90a4cb),
                      fontSize: 12,
                      fontFamily: 'Space Grotesk',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  widget.amount,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: _isHovered ? 16 : 15,
                    fontFamily: 'Space Grotesk',
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.trend,
                  style: TextStyle(
                    color: widget.trendColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    fontFamily: 'Space Grotesk',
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

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/currency_helper.dart';

class CategoryRankingPage extends StatefulWidget {
  const CategoryRankingPage({super.key});

  @override
  State<CategoryRankingPage> createState() => _CategoryRankingPageState();
}

class _CategoryRankingPageState extends State<CategoryRankingPage> {
  String selectedPeriod = 'Mois';
  final TextEditingController _searchController = TextEditingController();

  IconData _getCategoryIcon(String categoryName) {
    final nameLower = categoryName.toLowerCase();
    if (nameLower.contains('logement') || nameLower.contains('loyer')) return Icons.home;
    if (nameLower.contains('restaurant') || nameLower.contains('aliment')) return Icons.restaurant;
    if (nameLower.contains('shopping') || nameLower.contains('mode')) return Icons.shopping_bag;
    if (nameLower.contains('transport') || nameLower.contains('carburant')) return Icons.directions_car;
    if (nameLower.contains('santé') || nameLower.contains('bien')) return Icons.health_and_safety;
    if (nameLower.contains('abonnement')) return Icons.bolt;
    if (nameLower.contains('jeu') || nameLower.contains('divertissement')) return Icons.sports_esports;
    if (nameLower.contains('loisir')) return Icons.beach_access;
    if (nameLower.contains('éducation')) return Icons.school;
    return Icons.category;
  }

  Color _getCategoryColorByIndex(int index) {
    final colors = [
      const Color(0xFF0d59f2),
      const Color(0xFFA855F7),
      const Color(0xFF10b981),
      const Color(0xFFF59E0B),
      const Color(0xFFF43F5E),
      const Color(0xFF38BDF8),
      const Color(0xFF8B5CF6),
      const Color(0xFFEC4899),
    ];
    return colors[index % colors.length];
  }

  List<Map<String, dynamic>> _getDynamicCategories(BuildContext context) {
    final dashboardProvider = Provider.of<DashboardProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final transactions = dashboardProvider.transactions ?? [];
    final devise = authProvider.utilisateur?['devise'] ?? 'XOF';

    final now = DateTime.now();
    DateTime startDate;
    DateTime previousStartDate;
    DateTime previousEndDate;

    if (selectedPeriod == 'Semaine') {
      startDate = now.subtract(Duration(days: now.weekday - 1));
      previousStartDate = startDate.subtract(const Duration(days: 7));
      previousEndDate = startDate;
    } else if (selectedPeriod == 'Mois') {
      startDate = DateTime(now.year, now.month, 1);
      previousStartDate = DateTime(now.year, now.month - 1, 1);
      previousEndDate = DateTime(now.year, now.month, 0);
    } else {
      startDate = DateTime(now.year, 1, 1);
      previousStartDate = DateTime(now.year - 1, 1, 1);
      previousEndDate = DateTime(now.year - 1, 12, 31);
    }

    Map<String, double> currentPeriod = {};
    Map<String, double> previousPeriod = {};
    Map<String, int> transactionCounts = {};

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

        if (date.isAfter(startDate.subtract(const Duration(days: 1))) && date.isBefore(now.add(const Duration(days: 1)))) {
          currentPeriod[categorieName] = (currentPeriod[categorieName] ?? 0.0) + montant;
          transactionCounts[categorieName] = (transactionCounts[categorieName] ?? 0) + 1;
        } else if (date.isAfter(previousStartDate.subtract(const Duration(days: 1))) && date.isBefore(previousEndDate.add(const Duration(days: 1)))) {
          previousPeriod[categorieName] = (previousPeriod[categorieName] ?? 0.0) + montant;
        }
      }
    }

    List<Map<String, dynamic>> categoryList = [];
    currentPeriod.forEach((name, amount) {
      final previousAmount = previousPeriod[name] ?? 0.0;
      final count = transactionCounts[name] ?? 0;
      String variation;
      Color variationColor;
      IconData? variationIcon;

      if (previousAmount == 0) {
        variation = 'Nouveau';
        variationColor = Colors.blue;
        variationIcon = null;
      } else {
        final percentChange = ((amount - previousAmount) / previousAmount) * 100;
        if (percentChange.abs() < 2) {
          variation = 'Stable';
          variationColor = Colors.grey;
          variationIcon = null;
        } else {
          variation = '${percentChange >= 0 ? '+' : ''}${percentChange.toStringAsFixed(1)}%';
          variationColor = percentChange >= 0 ? Colors.green : Colors.red;
          variationIcon = percentChange >= 0 ? Icons.trending_up : Icons.trending_down;
        }
      }

      categoryList.add({
        'name': name,
        'amount': amount,
        'amountFormatted': CurrencyHelper.formatAmount(amount, devise),
        'count': count,
        'variation': variation,
        'variationColor': variationColor,
        'variationIcon': variationIcon,
      });
    });

    categoryList.sort((a, b) => (b['amount'] as double).compareTo(a['amount'] as double));

    for (int i = 0; i < categoryList.length; i++) {
      categoryList[i]['rank'] = i + 1;
      final color = _getCategoryColorByIndex(i);
      categoryList[i]['icon'] = _getCategoryIcon(categoryList[i]['name']);
      categoryList[i]['iconBg'] = color.withValues(alpha:0.1);
      categoryList[i]['iconColor'] = color;
      categoryList[i]['subtitle'] = '${categoryList[i]['name']} • ${categoryList[i]['count']} transaction${categoryList[i]['count'] > 1 ? 's' : ''}';
      categoryList[i]['badgeColor'] = i == 0 ? Colors.amber : (i == 1 ? Colors.grey : (i == 2 ? Colors.deepOrange : Colors.transparent));
    }

    return categoryList;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? Color(0xFF101622) : Color(0xFFF5F6F8),
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(60),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
            child: Row(
              children: [
                IconButton(
                  icon: Icon(Icons.arrow_back_ios_new, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                Expanded(
                  child: Text(
                    'Classement Catégories',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.spaceGrotesk(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                      color: Colors.white,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.filter_list, color: Colors.white),
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ),
      ),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Container(
              decoration: BoxDecoration(
                color: isDark ? Color(0xFF1e2638) : Color(0xFFE5E7EB),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  _buildPeriodTab('Semaine'),
                  _buildPeriodTab('Mois'),
                  _buildPeriodTab('Année'),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
            child: TextField(
              controller: _searchController,
              style: GoogleFonts.spaceGrotesk(fontSize: 14, color: isDark ? Colors.white : Colors.black),
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.search, color: isDark ? Colors.grey[400] : Colors.grey[700]),
                hintText: 'Rechercher une catégorie...',
                filled: true,
                fillColor: isDark ? Color(0xFF232B3E) : Color(0xFFE5E7EB),
                contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          SizedBox(height: 8),
          Consumer<DashboardProvider>(
            builder: (context, dashboardProvider, child) {
              final categories = _getDynamicCategories(context);
              if (categories.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Center(
                    child: Text(
                      'Aucune dépense disponible',
                      style: GoogleFonts.spaceGrotesk(color: Colors.grey),
                    ),
                  ),
                );
              }
              return Column(
                children: categories.map((cat) => _buildCategoryCard(cat, isDark)).toList(),
              );
            },
          ),
          SizedBox(height: 24),
          Consumer<DashboardProvider>(
            builder: (context, dashboardProvider, child) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildRecapCard(isDark, context),
              );
            },
          ),
          SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildPeriodTab(String label) {
    final isSelected = selectedPeriod == label;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => selectedPeriod = label),
        child: Container(
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected
                ? (isDark ? Color(0xFF101622) : Colors.white)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: isSelected
                ? [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))]
                : [],
          ),
          child: Text(
            label.toUpperCase(),
            style: GoogleFonts.spaceGrotesk(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: isSelected
                  ? Color(0xFF0d59f2)
                  : (isDark ? Colors.grey[400] : Colors.grey[600]),
              letterSpacing: 1.2,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryCard(Map<String, dynamic> cat, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? Color(0xFF1e2638) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark ? Colors.blueGrey.shade800.withValues(alpha:0.5) : Colors.grey.shade200.withValues(alpha:0.5),
          ),
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 2, offset: Offset(0, 1))],
        ),
        padding: EdgeInsets.all(16),
        child: Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: cat['iconBg'],
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(cat['icon'], color: cat['iconColor'], size: 28),
                ),
                if (cat['rank'] <= 3)
                  Positioned(
                    top: -8,
                    left: -8,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: cat['badgeColor'],
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: isDark ? Color(0xFF101622) : Colors.white, width: 2),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        cat['rank'].toString(),
                        style: GoogleFonts.spaceGrotesk(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    cat['name'],
                    style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  SizedBox(height: 2),
                  Text(
                    cat['subtitle'],
                    style: GoogleFonts.spaceGrotesk(fontSize: 11, color: isDark ? Colors.grey[400] : Colors.grey[600], fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  cat['amountFormatted'],
                  style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                SizedBox(height: 2),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (cat['variationIcon'] != null)
                      Icon(cat['variationIcon'], size: 14, color: cat['variationColor']),
                    SizedBox(width: 2),
                    Text(
                      cat['variation'],
                      style: GoogleFonts.spaceGrotesk(fontSize: 11, color: cat['variationColor'], fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecapCard(bool isDark, BuildContext context) {
    final categories = _getDynamicCategories(context);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final devise = authProvider.utilisateur?['devise'] ?? 'XOF';
    
    final totalDepenses = categories.fold<double>(0.0, (sum, cat) => sum + (cat['amount'] as double));
    final topCategory = categories.isNotEmpty ? categories.first['name'] : 'Aucune';
    
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1e2638), isDark ? Color(0xFF101622) : Color(0xFFF5F6F8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: isDark ? Colors.blueGrey.shade800.withValues(alpha:0.5) : Colors.grey.shade200.withValues(alpha:0.5)),
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4))],
      ),
      padding: EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Récapitulatif',
                  style: GoogleFonts.spaceGrotesk(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: Colors.grey[400],
                    letterSpacing: 1.2,
                  )),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Color(0xFF0d59f2).withValues(alpha:0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text('MOIS ACTUEL',
                    style: GoogleFonts.spaceGrotesk(
                      color: Color(0xFF0d59f2),
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                    )),
              ),
            ],
          ),
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Total Dépenses',
                        style: GoogleFonts.spaceGrotesk(fontSize: 12, color: Colors.grey[400])),
                    SizedBox(height: 2),
                    Text(CurrencyHelper.formatAmount(totalDepenses, devise),
                        style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.bold, fontSize: 20)),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Catégorie Max',
                        style: GoogleFonts.spaceGrotesk(fontSize: 12, color: Colors.grey[400])),
                    SizedBox(height: 2),
                    Text(topCategory,
                        style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0d59f2))),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Divider(color: isDark ? Colors.blueGrey.shade800.withValues(alpha:0.5) : Colors.grey.shade300.withValues(alpha:0.5)),
          SizedBox(height: 8),
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: Colors.green,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              SizedBox(width: 8),
              Text('Votre budget est respecté à 82%',
                  style: GoogleFonts.spaceGrotesk(fontSize: 11, color: Colors.grey[400], fontWeight: FontWeight.w500)),
            ],
          ),
        ],
      ),
    );
  }
}



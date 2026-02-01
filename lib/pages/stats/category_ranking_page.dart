import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CategoryRankingPage extends StatefulWidget {
  const CategoryRankingPage({Key? key}) : super(key: key);

  @override
  State<CategoryRankingPage> createState() => _CategoryRankingPageState();
}

class _CategoryRankingPageState extends State<CategoryRankingPage> {
  String selectedPeriod = 'Mois';
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, dynamic>> categories = [
    {
      'rank': 1,
      'icon': Icons.home,
      'iconBg': Color(0xFF0d59f2).withOpacity(0.1),
      'iconColor': Color(0xFF0d59f2),
      'name': 'Loyer & Charges',
      'subtitle': 'Logement • 3 transactions',
      'amount': '1,102.50 €',
      'variation': 'Stable',
      'variationColor': Colors.grey,
      'variationIcon': null,
      'badgeColor': Colors.amber,
    },
    {
      'rank': 2,
      'icon': Icons.restaurant,
      'iconBg': Color(0xFFA855F7).withOpacity(0.1),
      'iconColor': Color(0xFFA855F7),
      'name': 'Restaurants & Bars',
      'subtitle': 'Alimentation • 12 transactions',
      'amount': '412.00 €',
      'variation': '+5.2%',
      'variationColor': Colors.green,
      'variationIcon': Icons.trending_up,
      'badgeColor': Colors.grey,
    },
    {
      'rank': 3,
      'icon': Icons.shopping_bag,
      'iconBg': Colors.green.withOpacity(0.1),
      'iconColor': Colors.green,
      'name': 'Shopping & Mode',
      'subtitle': 'Loisirs • 5 transactions',
      'amount': '245.80 €',
      'variation': '-12.8%',
      'variationColor': Colors.red,
      'variationIcon': Icons.trending_down,
      'badgeColor': Colors.deepOrange,
    },
    {
      'rank': 4,
      'icon': Icons.directions_car,
      'iconBg': Colors.amber.withOpacity(0.1),
      'iconColor': Colors.amber,
      'name': 'Transport & Carburant',
      'subtitle': 'Quotidien • 8 transactions',
      'amount': '189.20 €',
      'variation': '+2.4%',
      'variationColor': Colors.green,
      'variationIcon': Icons.trending_up,
      'badgeColor': Colors.transparent,
    },
    {
      'rank': 5,
      'icon': Icons.health_and_safety,
      'iconBg': Colors.pink.withOpacity(0.1),
      'iconColor': Colors.pink,
      'name': 'Santé & Bien-être',
      'subtitle': 'Services • 2 transactions',
      'amount': '95.00 €',
      'variation': '-4.1%',
      'variationColor': Colors.red,
      'variationIcon': Icons.trending_down,
      'badgeColor': Colors.transparent,
    },
    {
      'rank': 6,
      'icon': Icons.bolt,
      'iconBg': Colors.cyan.withOpacity(0.1),
      'iconColor': Colors.cyan,
      'name': 'Abonnements',
      'subtitle': 'Digital • 4 transactions',
      'amount': '42.90 €',
      'variation': 'Stable',
      'variationColor': Colors.grey,
      'variationIcon': null,
      'badgeColor': Colors.transparent,
    },
    {
      'rank': 7,
      'icon': Icons.sports_esports,
      'iconBg': Colors.indigo.withOpacity(0.1),
      'iconColor': Colors.indigo,
      'name': 'Jeux & Divertissement',
      'subtitle': 'Loisirs • 1 transaction',
      'amount': '29.99 €',
      'variation': '-65.0%',
      'variationColor': Colors.red,
      'variationIcon': Icons.trending_down,
      'badgeColor': Colors.transparent,
    },
  ];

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
          ...categories.map((cat) => _buildCategoryCard(cat, isDark)).toList(),
          SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _buildRecapCard(isDark),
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
            color: isDark ? Colors.blueGrey.shade800.withOpacity(0.5) : Colors.grey.shade200.withOpacity(0.5),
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
                  cat['amount'],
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

  Widget _buildRecapCard(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1e2638), isDark ? Color(0xFF101622) : Color(0xFFF5F6F8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: isDark ? Colors.blueGrey.shade800.withOpacity(0.5) : Colors.grey.shade200.withOpacity(0.5)),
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
                  color: Color(0xFF0d59f2).withOpacity(0.2),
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
                    Text('2,117.39 €',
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
                    Text('Loyer & Charges',
                        style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0d59f2))),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Divider(color: isDark ? Colors.blueGrey.shade800.withOpacity(0.5) : Colors.grey.shade300.withOpacity(0.5)),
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

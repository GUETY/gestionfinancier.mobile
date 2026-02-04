import 'package:flutter/material.dart';

class SelectIncomeCategoryPage extends StatefulWidget {
  final String? initialCategory;
  
  const SelectIncomeCategoryPage({Key? key, this.initialCategory}) : super(key: key);

  @override
  State<SelectIncomeCategoryPage> createState() => _SelectIncomeCategoryPageState();
}

class _SelectIncomeCategoryPageState extends State<SelectIncomeCategoryPage> {
  late String selectedCategory;
  String searchQuery = "";

  final List<Map<String, dynamic>> categories = [
    {'name': 'Salaire', 'icon': Icons.account_balance_wallet, 'color': const Color(0xFF0df259)},
    {'name': 'Freelance', 'icon': Icons.business_center, 'color': const Color(0xFF64748b)},
    {'name': 'Cadeau', 'icon': Icons.redeem, 'color': const Color(0xFF64748b)},
    {'name': 'Investissement', 'icon': Icons.trending_up, 'color': const Color(0xFF64748b)},
    {'name': 'Bonus', 'icon': Icons.military_tech, 'color': const Color(0xFF64748b)},
    {'name': 'Remboursement', 'icon': Icons.payments, 'color': const Color(0xFF64748b)},
    {'name': 'Vente', 'icon': Icons.sell, 'color': const Color(0xFF64748b)},
    {'name': 'Location', 'icon': Icons.apartment, 'color': const Color(0xFF64748b)},
    {'name': 'Intérêts', 'icon': Icons.savings, 'color': const Color(0xFF64748b)},
    {'name': 'Dividendes', 'icon': Icons.pie_chart, 'color': const Color(0xFF64748b)},
    {'name': 'Autres', 'icon': Icons.category, 'color': const Color(0xFF64748b)},
    {'name': 'Aide Sociale', 'icon': Icons.volunteer_activism, 'color': const Color(0xFF64748b)},
  ];

  @override
  void initState() {
    super.initState();
    selectedCategory = widget.initialCategory ?? 'Salaire';
  }

  List<Map<String, dynamic>> get filteredCategories {
    if (searchQuery.isEmpty) return categories;
    return categories.where((cat) => 
      cat['name'].toString().toLowerCase().contains(searchQuery.toLowerCase())
    ).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0a0d0b),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF0a0d0b).withOpacity(0.8),
                border: const Border(bottom: BorderSide(color: Colors.white10, width: 1)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => Navigator.of(context).pop(selectedCategory),
                          child: const Center(
                            child: Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
                          ),
                        ),
                      ),
                    ),
                    const Expanded(
                      child: Text(
                        'Catégories de Revenus',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 40),
                  ],
                ),
              ),
            ),
            // Search Bar
            Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF161d18),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFF2d3d32)),
                ),
                child: TextField(
                  onChanged: (value) => setState(() => searchQuery = value),
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Rechercher une catégorie...',
                    hintStyle: TextStyle(color: Colors.grey.shade600),
                    prefixIcon: Icon(Icons.search, color: Colors.grey.shade600),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                ),
              ),
            ),
            // Categories Grid
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 1.6,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: filteredCategories.length,
                      itemBuilder: (context, index) {
                        final category = filteredCategories[index];
                        final isSelected = selectedCategory == category['name'];
                        return GestureDetector(
                          onTap: () {
                            setState(() => selectedCategory = category['name']);
                            Future.delayed(const Duration(milliseconds: 200), () {
                              Navigator.of(context).pop(selectedCategory);
                            });
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isSelected ? const Color(0xFF0df259) : const Color(0xFF2d3d32),
                                width: isSelected ? 2 : 1,
                              ),
                              color: const Color(0xFF161d18),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: const Color(0xFF0df259).withOpacity(0.3),
                                        blurRadius: 15,
                                      ),
                                    ]
                                  : [],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(left: 16, top: 8),
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                      color: isSelected 
                                          ? const Color(0xFF0df259).withOpacity(0.2)
                                          : Colors.white.withOpacity(0.05),
                                    ),
                                    child: Icon(
                                      category['icon'],
                                      color: isSelected ? const Color(0xFF0df259) : const Color(0xFF64748b),
                                      size: 24,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(left: 16, top: 12, bottom: 8),
                                  child: Text(
                                    category['name'],
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
            // Bottom indicator
            Container(
              height: 32,
              alignment: Alignment.center,
              child: Container(
                width: 128,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

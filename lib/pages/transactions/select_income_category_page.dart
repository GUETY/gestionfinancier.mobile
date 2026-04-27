import 'package:flutter/material.dart';

class SelectIncomeCategoryPage extends StatefulWidget {
  final String? initialCategory;
  final String? selectedCategoryId;
  final List<dynamic> categories;
  
  const SelectIncomeCategoryPage({
    super.key,
    this.initialCategory,
    this.selectedCategoryId,
    this.categories = const [],
  });

  @override
  State<SelectIncomeCategoryPage> createState() => _SelectIncomeCategoryPageState();
}

class _SelectIncomeCategoryPageState extends State<SelectIncomeCategoryPage> {
  late String selectedCategory;
  String? selectedCategoryId;
  String searchQuery = "";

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

  @override
  void initState() {
    super.initState();
    selectedCategory = widget.initialCategory ?? 'Salaire';
    selectedCategoryId = widget.selectedCategoryId;
  }

  List<Map<String, dynamic>> get filteredCategories {
    final source = widget.categories
        .map((cat) => Map<String, dynamic>.from(cat as Map))
        .toList();
    if (searchQuery.isEmpty) return source;
    return source.where((cat) => 
      (cat['nom'] ?? '').toString().toLowerCase().contains(searchQuery.toLowerCase())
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
                color: const Color(0xFF0a0d0b).withValues(alpha: 0.8),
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
                          onTap: () => Navigator.of(context).pop({
                            'id': selectedCategoryId,
                            'name': selectedCategory,
                          }),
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
                        final categoryId = category['_id']?.toString();
                        final categoryName = (category['nom'] ?? 'Autre').toString();
                        final categoryIcon = (category['icone'] ?? '💰').toString();
                        final isSelected = selectedCategoryId == categoryId;
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedCategory = categoryName;
                              selectedCategoryId = categoryId;
                            });
                            final navigator = Navigator.of(context);
                            Future.delayed(const Duration(milliseconds: 200), () {
                              if (!mounted) return;
                              navigator.pop({
                                'id': selectedCategoryId,
                                'name': selectedCategory,
                              });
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
                                        color: const Color(0xFF0df259).withValues(alpha: 0.3),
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
                                          ? const Color(0xFF0df259).withValues(alpha: 0.2)
                                          : Colors.white.withValues(alpha: 0.05),
                                    ),
                                    child: Icon(
                                      _getIconFromEmoji(categoryIcon),
                                      color: isSelected ? const Color(0xFF0df259) : const Color(0xFF64748b),
                                      size: 24,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(left: 16, top: 12, bottom: 8),
                                  child: Text(
                                    categoryName,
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
                  color: Colors.white.withValues(alpha: 0.2),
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



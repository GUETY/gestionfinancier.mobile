import 'package:flutter/material.dart';

class SelectCategoryPage extends StatefulWidget {
  final String? selectedCategory;
  
  const SelectCategoryPage({super.key, this.selectedCategory});

  @override
  State<SelectCategoryPage> createState() => _SelectCategoryPageState();
}

class _SelectCategoryPageState extends State<SelectCategoryPage> {
  late String selectedCategory;
  String searchQuery = "";

  final List<Map<String, dynamic>> allCategories = [
    {'name': 'Nourriture', 'icon': Icons.restaurant},
    {'name': 'Transport', 'icon': Icons.directions_car},
    {'name': 'Shopping', 'icon': Icons.shopping_bag},
    {'name': 'Santé', 'icon': Icons.health_and_safety},
    {'name': 'Loisirs', 'icon': Icons.movie},
    {'name': 'Éducation', 'icon': Icons.school},
    {'name': 'Voyage', 'icon': Icons.flight},
    {'name': 'Courses', 'icon': Icons.local_grocery_store},
    {'name': 'Loyer', 'icon': Icons.home},
    {'name': 'Services', 'icon': Icons.bolt},
    {'name': 'Abos', 'icon': Icons.event_repeat},
    {'name': 'Assurance', 'icon': Icons.shield},
  ];

  @override
  void initState() {
    super.initState();
    selectedCategory = widget.selectedCategory ?? 'Nourriture';
  }

  List<Map<String, dynamic>> get filteredCategories {
    if (searchQuery.isEmpty) return allCategories;
    return allCategories
        .where((cat) => cat['name'].toLowerCase().contains(searchQuery.toLowerCase()))
        .toList();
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
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.transparent,
                      ),
                      child: const Icon(Icons.close, color: Color(0xFF90a4cb), size: 28),
                    ),
                  ),
                  const Text(
                    'Catégorie',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            // Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF182234),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white10),
                ),
                child: TextField(
                  onChanged: (value) => setState(() => searchQuery = value),
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: const InputDecoration(
                    hintText: 'Rechercher une catégorie...',
                    hintStyle: TextStyle(color: Color(0xFF64748b)),
                    prefixIcon: Icon(Icons.search, color: Color(0xFF64748b)),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Categories Grid
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 1.0,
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
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected ? const Color(0xFF0d59f2) : Colors.white10,
                            width: 2,
                          ),
                          color: isSelected 
                              ? const Color(0xFF0d59f2).withValues(alpha:0.1) 
                              : const Color(0xFF182234),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: const Color(0xFF0d59f2).withValues(alpha:0.4),
                                    blurRadius: 15,
                                  ),
                                ]
                              : [],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                color: isSelected 
                                    ? const Color(0xFF0d59f2) 
                                    : const Color(0xFF2a3f5f),
                              ),
                              child: Icon(
                                category['icon'],
                                color: isSelected ? Colors.white : const Color(0xFF64748b),
                                size: 28,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              category['name'].toUpperCase(),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            // Confirm Button
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFF101622).withValues(alpha:0.0),
                    const Color(0xFF101622),
                  ],
                ),
              ),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0d59f2),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  elevation: 8,
                  shadowColor: const Color(0xFF0d59f2).withValues(alpha:0.3),
                  minimumSize: const Size.fromHeight(56),
                ),
                onPressed: () {
                  Navigator.of(context).pop(selectedCategory);
                },
                child: const Text(
                  'Confirmer la Catégorie',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}



import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';
import '../../utils/currency_helper.dart';

class AddSavingsGoalPage extends StatefulWidget {
  const AddSavingsGoalPage({Key? key}) : super(key: key);

  @override
  State<AddSavingsGoalPage> createState() => _AddSavingsGoalPageState();
}

class _AddSavingsGoalPageState extends State<AddSavingsGoalPage> {
  final ApiService _apiService = ApiService();
  final _nomController = TextEditingController();
  final _montantController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  bool isPriority = false;
  bool _chargement = false;
  DateTime? _dateEcheance;
  String? _categorieSelectionnee;
  IconData? _iconeSelectionnee;
  Color? _couleurSelectionnee;

  final List<Map<String, dynamic>> _categories = [
    {'nom': 'Voiture', 'icone': Icons.directions_car, 'couleur': Colors.blue},
    {'nom': 'Vacances', 'icone': Icons.beach_access, 'couleur': Colors.teal},
    {'nom': 'Urgence', 'icone': Icons.security, 'couleur': const Color(0xFF0d59f2)},
    {'nom': 'Maison', 'icone': Icons.home, 'couleur': Colors.orange},
    {'nom': 'Education', 'icone': Icons.school, 'couleur': Colors.purple},
    {'nom': 'Mariage', 'icone': Icons.favorite, 'couleur': Colors.pink},
    {'nom': 'Retraite', 'icone': Icons.elderly, 'couleur': Colors.green},
    {'nom': 'Electronique', 'icone': Icons.devices, 'couleur': Colors.indigo},
    {'nom': 'Santé', 'icone': Icons.health_and_safety, 'couleur': Colors.redAccent},
    {'nom': 'Business', 'icone': Icons.business_center, 'couleur': Colors.brown},
    {'nom': 'Sport', 'icone': Icons.sports_soccer, 'couleur': Colors.lightGreen},
    {'nom': 'Autre', 'icone': Icons.savings, 'couleur': const Color(0xFF0d59f2)},
  ];

  @override
  void dispose() {
    _nomController.dispose();
    _montantController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _creerObjectif() async {
        if (_dateEcheance == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Veuillez sélectionner une date d\'échéance'),
              backgroundColor: Color(0xFFF43F5E),
            ),
          );
          return;
        }
    if (_nomController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez entrer un nom pour l\'objectif'),
          backgroundColor: Color(0xFFF43F5E),
        ),
      );
      return;
    }

    final montant = double.tryParse(_montantController.text);
    if (montant == null || montant <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez entrer un montant valide'),
          backgroundColor: Color(0xFFF43F5E),
        ),
      );
      return;
    }

    setState(() => _chargement = true);

    try {
      await _apiService.creerObjectif(
        nom: _nomController.text,
        montantCible: montant,
        description: _descriptionController.text.isEmpty ? null : _descriptionController.text,
        categorie: _categorieSelectionnee,
        dateEcheance: _dateEcheance?.toIso8601String(),
        icone: _iconeSelectionnee?.codePoint.toString(),
        couleur: _couleurSelectionnee != null 
            ? '#${_couleurSelectionnee!.value.toRadixString(16).substring(2)}' 
            : null,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Objectif créé avec succès !'),
            backgroundColor: Color(0xFF10b981),
          ),
        );
        Navigator.pop(context, true); // Retourner true pour indiquer le succès
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: const Color(0xFFF43F5E),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _chargement = false);
      }
    }
  }

  void _afficherSelectionCategorie() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF182234),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.7,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Choisir une catégorie',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.0,
                ),
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final isSelected = _categorieSelectionnee == cat['nom'];
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _categorieSelectionnee = cat['nom'];
                        _iconeSelectionnee = cat['icone'];
                        _couleurSelectionnee = cat['couleur'];
                      });
                      Navigator.pop(context);
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected 
                            ? (cat['couleur'] as Color).withOpacity(0.2)
                            : const Color(0xFF101622),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected 
                              ? cat['couleur'] as Color
                              : Colors.white10,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            cat['icone'] as IconData,
                            color: cat['couleur'] as Color,
                            size: 32,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            cat['nom'],
                            style: TextStyle(
                              color: isSelected ? Colors.white : const Color(0xFF90a4cb),
                              fontSize: 12,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: const Color(0xFF101622),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Nouvel Objectif',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    const Text('Catégorie & Icône', style: TextStyle(color: Color(0xFF90a4cb), fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: _afficherSelectionCategorie,
                      child: Container(
                        width: double.infinity,
                        height: 160,
                        decoration: BoxDecoration(
                          color: const Color(0xFF182234),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: Colors.white10, width: 2, style: BorderStyle.solid),
                        ),
                        child: _categorieSelectionnee == null
                            ? Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF0d59f2).withOpacity(0.1),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.category, color: Color(0xFF0d59f2), size: 32),
                                  ),
                                  const SizedBox(height: 8),
                                  const Text('Choisir une catégorie', style: TextStyle(color: Color(0xFF90a4cb), fontSize: 15)),
                                ],
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 80,
                                    height: 80,
                                    decoration: BoxDecoration(
                                      color: _couleurSelectionnee!.withOpacity(0.15),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(_iconeSelectionnee, color: _couleurSelectionnee, size: 48),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    _categorieSelectionnee!,
                                    style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'Toucher pour changer',
                                    style: TextStyle(color: Color(0xFF90a4cb), fontSize: 12),
                                  ),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Nom de l'objectif
                    const Text("Nom de l'objectif", style: TextStyle(color: Color(0xFF90a4cb), fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF182234),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: TextField(
                        controller: _nomController,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
                        decoration: const InputDecoration(
                          hintText: 'ex: Maison, Voyage, Mariage...',
                          hintStyle: TextStyle(color: Color(0xFF64748b)),
                          border: InputBorder.none,
                          prefixIcon: Icon(Icons.label, color: Color(0xFF64748b)),
                          contentPadding: EdgeInsets.symmetric(vertical: 18, horizontal: 0),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Montant cible
                    Consumer<AuthProvider>(
                      builder: (context, authProvider, _) {
                        final devise = authProvider.utilisateur?['devise'] ?? 'XOF';
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Montant cible (${CurrencyHelper.getSymbol(devise)})',
                              style: const TextStyle(color: Color(0xFF90a4cb), fontWeight: FontWeight.w500),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFF182234),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Colors.white10),
                              ),
                              child: Row(
                                children: [
                                  const SizedBox(width: 8),
                                  const Icon(Icons.payments, color: Color(0xFF64748b)),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: TextField(
                                      controller: _montantController,
                                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
                                      decoration: const InputDecoration(
                                        hintText: '0.00',
                                        hintStyle: TextStyle(color: Color(0xFF64748b)),
                                        border: InputBorder.none,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    CurrencyHelper.getSymbol(devise),
                                    style: const TextStyle(color: Color(0xFF64748b), fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(width: 12),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    // Date cible
                    const Text('Date cible', style: TextStyle(color: Color(0xFF90a4cb), fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF182234),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: 8),
                          const Icon(Icons.calendar_month, color: Color(0xFF64748b)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: GestureDetector(
                              onTap: () async {
                                DateTime? picked = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime.now().add(const Duration(days: 30)),
                                  firstDate: DateTime.now(),
                                  lastDate: DateTime(2100),
                                  builder: (context, child) {
                                    return Theme(
                                      data: ThemeData.dark().copyWith(
                                        colorScheme: const ColorScheme.dark(
                                          primary: Color(0xFF0d59f2),
                                        ),
                                      ),
                                      child: child!,
                                    );
                                  },
                                );
                                if (picked != null) {
                                  setState(() {
                                    _dateEcheance = picked;
                                  });
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 18),
                                child: Text(
                                  _dateEcheance != null
                                      ? '${_dateEcheance!.day.toString().padLeft(2, '0')}/${_dateEcheance!.month.toString().padLeft(2, '0')}/${_dateEcheance!.year}'
                                      : 'Choisir une date',
                                  style: TextStyle(
                                    color: _dateEcheance != null ? Colors.white : const Color(0xFF64748b),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Description (optionnel)
                    const Text('Description (optionnel)', style: TextStyle(color: Color(0xFF90a4cb), fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF182234),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: TextField(
                        controller: _descriptionController,
                        maxLines: 3,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
                        decoration: const InputDecoration(
                          hintText: 'Pourquoi cet objectif est important pour vous...',
                          hintStyle: TextStyle(color: Color(0xFF64748b)),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.all(16),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Objectif prioritaire
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF182234),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: Colors.orange.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.star, color: Colors.orange, size: 20),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  Text('Objectif prioritaire', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                                  Text('PLACER EN HAUT DE LA LISTE', style: TextStyle(color: Color(0xFF64748b), fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 1)),
                                ],
                              ),
                            ],
                          ),
                          Switch(
                            value: isPriority,
                            onChanged: (val) => setState(() => isPriority = val),
                            activeColor: const Color(0xFF0d59f2),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
            // Bouton principal en bas
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0d59f2),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  elevation: 8,
                  shadowColor: const Color(0xFF0d59f2).withOpacity(0.3),
                ),
                onPressed: _chargement ? null : _creerObjectif,
                child: _chargement
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Text("Créer l'Objectif", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: Colors.white)),
                          SizedBox(width: 8),
                          Icon(Icons.check_circle, color: Colors.white),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

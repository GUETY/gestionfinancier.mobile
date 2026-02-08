import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../widgets/dashboard_nav_bar.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';
import '../../utils/currency_helper.dart';
import 'all_savings_projects_page.dart';
import 'add_savings_goal_page.dart';

class SavingsGoalsPage extends StatefulWidget {
  const SavingsGoalsPage({Key? key}) : super(key: key);

  @override
  State<SavingsGoalsPage> createState() => _SavingsGoalsPageState();
}

class _SavingsGoalsPageState extends State<SavingsGoalsPage> {
  final ApiService _apiService = ApiService();
  List<dynamic> _objectifs = [];
  bool _chargement = true;
  String? _erreur;
  double _totalEpargne = 0.0;
  double _variation = 0.0;

  @override
  void initState() {
    super.initState();
    _chargerObjectifs();
  }

  Future<void> _chargerObjectifs() async {
    setState(() {
      _chargement = true;
      _erreur = null;
    });

    try {
      final objectifs = await _apiService.obtenirObjectifs();
      setState(() {
        _objectifs = objectifs;
        _calculerStatistiques();
        _chargement = false;
      });
    } catch (e) {
      setState(() {
        _erreur = e.toString();
        _chargement = false;
      });
    }
  }

  void _calculerStatistiques() {
    _totalEpargne = 0.0;
    double contributionsMoisActuel = 0.0;
    double contributionsMoisPrecedent = 0.0;
    
    final now = DateTime.now();
    final debutMoisActuel = DateTime(now.year, now.month, 1);
    final debutMoisPrecedent = DateTime(now.year, now.month - 1, 1);
    final finMoisPrecedent = DateTime(now.year, now.month, 0, 23, 59, 59);
    
    for (var objectif in _objectifs) {
      final montantActuel = (objectif['montantActuel'] as num?)?.toDouble() ?? 0.0;
      _totalEpargne += montantActuel;
      
      // Calculer les contributions par période à partir de l'historique
      final historique = objectif['historique'] as List?;
      if (historique != null) {
        for (var contribution in historique) {
          try {
            final dateContribution = DateTime.parse(contribution['date']);
            final montant = (contribution['montant'] as num?)?.toDouble() ?? 0.0;
            
            // Contributions du mois actuel
            if (dateContribution.isAfter(debutMoisActuel) || 
                dateContribution.isAtSameMomentAs(debutMoisActuel)) {
              contributionsMoisActuel += montant;
            }
            // Contributions du mois précédent
            else if (dateContribution.isAfter(debutMoisPrecedent) && 
                     dateContribution.isBefore(finMoisPrecedent)) {
              contributionsMoisPrecedent += montant;
            }
          } catch (e) {
            // Ignorer les dates invalides
          }
        }
      }
    }
    
    // Calculer la variation en pourcentage
    if (contributionsMoisPrecedent > 0) {
      _variation = ((contributionsMoisActuel - contributionsMoisPrecedent) / contributionsMoisPrecedent) * 100;
    } else if (contributionsMoisActuel > 0) {
      _variation = 100.0; // 100% d'augmentation si aucune contribution le mois précédent
    } else {
      _variation = 0.0;
    }
  }

  IconData _getIconFromCategory(String? category) {
    switch (category?.toLowerCase()) {
      case 'voiture':
      case 'vehicule':
        return Icons.directions_car;
      case 'vacances':
      case 'voyage':
        return Icons.beach_access;
      case 'urgence':
      case 'sécurité':
        return Icons.security;
      case 'maison':
      case 'logement':
        return Icons.home;
      case 'education':
      case 'etudes':
        return Icons.school;
      case 'mariage':
        return Icons.favorite;
      case 'retraite':
        return Icons.elderly;
      case 'electronique':
        return Icons.devices;
      default:
        return Icons.savings;
    }
  }

  Color _getColorFromCategory(String? category) {
    switch (category?.toLowerCase()) {
      case 'voiture':
      case 'vehicule':
        return Colors.blue;
      case 'vacances':
      case 'voyage':
        return Colors.teal;
      case 'urgence':
      case 'sécurité':
        return const Color(0xFF0d59f2);
      case 'maison':
      case 'logement':
        return Colors.orange;
      case 'education':
      case 'etudes':
        return Colors.purple;
      case 'mariage':
        return Colors.pink;
      case 'retraite':
        return Colors.green;
      case 'electronique':
        return Colors.indigo;
      default:
        return const Color(0xFF0d59f2);
    }
  }

  String _calculateDaysLeft(String? dateEcheance) {
    if (dateEcheance == null) return 'Pas de limite';
    try {
      final deadline = DateTime.parse(dateEcheance);
      final now = DateTime.now();
      final diff = deadline.difference(now).inDays;
      
      if (diff < 0) return 'Échéance dépassée';
      if (diff == 0) return 'Aujourd\'hui';
      if (diff == 1) return '1 jour restant';
      if (diff < 30) return '$diff jours restants';
      if (diff < 60) return '${(diff / 30).round()} mois restant';
      return '${(diff / 30).round()} mois restants';
    } catch (e) {
      return 'Date invalide';
    }
  }

  void _naviguerVers(int index) {
    if (index == 2) return; // Déjà sur la page objectifs
    
    String routeName;
    switch (index) {
      case 0:
        routeName = '/dashboard';
        break;
      case 1:
        routeName = '/transactions';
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
    
    Navigator.of(context).pushReplacementNamed(
      routeName,
    );
  }

  Future<void> _ajouterContribution(String objectifId, String nom) async {
    final controller = TextEditingController();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final devise = authProvider.utilisateur?['devise'] ?? 'XOF';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF182234),
        title: Text(
          'Ajouter à: $nom',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            labelText: 'Montant',
            labelStyle: const TextStyle(color: Colors.white70),
            suffixText: CurrencyHelper.getSymbol(devise),
            suffixStyle: const TextStyle(color: Color(0xFF0d59f2)),
            enabledBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Colors.white24),
              borderRadius: BorderRadius.circular(12),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Color(0xFF0d59f2)),
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler', style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0d59f2),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () async {
              final montant = double.tryParse(controller.text);
              if (montant != null && montant > 0) {
                Navigator.pop(context);
                try {
                  await _apiService.ajouterContributionObjectif(
                    objectifId,
                    montant,
                    'Contribution manuelle',
                  );
                  _chargerObjectifs();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Contribution ajoutée avec succès'),
                        backgroundColor: Color(0xFF10b981),
                      ),
                    );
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
                }
              }
            },
            child: const Text('Ajouter', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final authProvider = Provider.of<AuthProvider>(context);
    final devise = authProvider.utilisateur?['devise'] ?? 'XOF';
    
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF101622) : const Color(0xFFF5F6F8),
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // TopAppBar
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                        const Expanded(
                          child: Text(
                            "Objectifs d'Épargne",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Space Grotesk',
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.more_vert, color: Colors.white),
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Stats Summary Card
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF0d59f2), Color(0xFF0a48c4)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.blue.withOpacity(0.15),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: const [
                              Icon(Icons.account_balance_wallet, color: Colors.white70, size: 20),
                              SizedBox(width: 6),
                              Text('Total Épargné', style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          _chargement
                            ? const SizedBox(
                                height: 40,
                                child: Center(
                                  child: SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                    ),
                                  ),
                                ),
                              )
                            : Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    CurrencyHelper.formatAmount(_totalEpargne, devise).replaceAll(CurrencyHelper.getSymbol(devise), ''),
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 32),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    CurrencyHelper.getSymbol(devise),
                                    style: const TextStyle(color: Colors.white70, fontSize: 20),
                                  ),
                                ],
                              ),
                          const SizedBox(height: 12),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.10),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.white.withOpacity(0.10)),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.trending_up, color: Color(0xFF2dd4bf), size: 16),
                                const SizedBox(width: 6),
                                Text(
                                  _variation >= 0 ? '+${_variation.toStringAsFixed(1)}% ce mois-ci' : '${_variation.toStringAsFixed(1)}% ce mois-ci',
                                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Section Header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Vos Projets', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white)),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const AllSavingsProjectsPage(),
                              ),
                            );
                          },
                          child: const Text('Voir tout', style: TextStyle(color: Color(0xFF0d59f2), fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                  // Goals List
                  Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: _chargement
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.all(32.0),
                              child: CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF0d59f2)),
                              ),
                            ),
                          )
                        : _objectifs.isEmpty
                            ? Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(32.0),
                                  child: Column(
                                    children: [
                                      Icon(
                                        Icons.savings_outlined,
                                        size: 64,
                                        color: Colors.grey.shade600,
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        'Aucun objectif d\'épargne',
                                        style: TextStyle(
                                          fontSize: 16,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Créez votre premier objectif',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.grey.shade500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : Column(
                                children: _objectifs.take(3).map((objectif) {
                                  final montantCible = (objectif['montantCible'] as num).toDouble();
                                  final montantActuel = (objectif['montantActuel'] as num?)?.toDouble() ?? 0.0;
                                  final progress = montantCible > 0 ? montantActuel / montantCible : 0.0;

                                  return _goalCard(
                                    context,
                                    objectifId: objectif['_id'],
                                    title: objectif['nom'] ?? 'Sans nom',
                                    progress: progress,
                                    montantActuel: montantActuel,
                                    montantCible: montantCible,
                                    devise: devise,
                                    daysLeft: _calculateDaysLeft(objectif['dateEcheance']),
                                    icon: _getIconFromCategory(objectif['categorie']),
                                    color: _getColorFromCategory(objectif['categorie']),
                                  );
                                }).toList(),
                              ),
                  ),
                ],
              ),
            ),
            // Floating Action Button
            Positioned(
              bottom: 80,
              right: 24,
              child: FloatingActionButton(
                backgroundColor: const Color(0xFF0d59f2),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AddSavingsGoalPage(),
                    ),
                  );
                },
                child: const Icon(Icons.add, color: Colors.white, size: 32),
              ),
            ),
            // Barre de navigation en bas
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: DashboardNavBar(
                selectedIndex: 2, // 2 pour la page objectifs
                onItemTapped: _naviguerVers,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _goalCard(BuildContext context, {
    required String objectifId,
    required String title,
    required double progress,
    required double montantActuel,
    required double montantCible,
    required String devise,
    required String daysLeft,
    required IconData icon,
    required Color color,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF182234) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: isDark ? Colors.white10 : Colors.grey.shade200.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white)),
                  const SizedBox(height: 2),
                  Text(
                    '${CurrencyHelper.formatAmount(montantActuel, devise)} / ${CurrencyHelper.formatAmount(montantCible, devise)}',
                    style: TextStyle(color: isDark ? const Color(0xFF90a4cb) : Colors.grey[700], fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.schedule, color: color, size: 16),
                      const SizedBox(width: 4),
                      Text(daysLeft, style: TextStyle(color: isDark ? const Color(0xFF90a4cb) : Colors.grey[700], fontSize: 12, fontWeight: FontWeight.w500)),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 40,
                      height: 40,
                      child: CircularProgressIndicator(
                        value: progress,
                        backgroundColor: Colors.white10,
                        valueColor: AlwaysStoppedAnimation<Color>(color),
                        strokeWidth: 4,
                      ),
                    ),
                    Text('${(progress * 100).round()}%', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.white)),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: 80,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0d59f2),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 10),
                      elevation: 0,
                    ),
                    onPressed: progress >= 1.0 ? null : () => _ajouterContribution(objectifId, title),
                    child: Text(
                      progress >= 1.0 ? 'Atteint' : 'Ajouter',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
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

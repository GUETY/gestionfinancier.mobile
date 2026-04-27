import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';
import '../../utils/currency_helper.dart';

class AllSavingsProjectsPage extends StatefulWidget {
  const AllSavingsProjectsPage({super.key});

  @override
  State<AllSavingsProjectsPage> createState() => _AllSavingsProjectsPageState();
}

class _AllSavingsProjectsPageState extends State<AllSavingsProjectsPage> {
  final ApiService _apiService = ApiService();
  List<dynamic> _objectifs = [];
  bool _chargement = true;
  String? _erreur;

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
        _chargement = false;
      });
    } catch (e) {
      setState(() {
        _erreur = e.toString();
        _chargement = false;
      });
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
      case 'secur<unk>té':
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

  Future<void> _ajouterContribution(String objectifId, String nom) async {
    final controller = TextEditingController();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final devise = authProvider.utilisateur?['devise'] ?? 'XOF';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setStateDialog) {
          final loading = ValueNotifier<bool>(false);
          return AlertDialog(
            backgroundColor: const Color(0xFF182234),
            title: Text(
              'Ajouter à: $nom',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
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
                if (loading.value)
                  const Padding(
                    padding: EdgeInsets.only(top: 16.0),
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF0d59f2)),
                    ),
                  ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Annuler', style: TextStyle(color: Colors.white70)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0d59f2),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: loading.value
                    ? null
                    : () async {
                        final montant = double.tryParse(controller.text);
                        if (montant != null && montant > 0) {
                          setStateDialog(() => loading.value = true);
                          try {
                            await _apiService.ajouterContributionObjectif(
                              objectifId,
                              montant,
                              'Contribution manuelle',
                            );
                            if (!dialogContext.mounted || !mounted) return;
                            Navigator.pop(dialogContext);
                            setState(() => _chargement = true);
                            await _chargerObjectifs();
                            if (!mounted) return;
                            setState(() => _chargement = false);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Contribution ajoutée avec succès'),
                                backgroundColor: Color(0xFF10b981),
                              ),
                            );
                          } catch (e) {
                            setStateDialog(() => loading.value = false);
                            if (!dialogContext.mounted || !mounted) return;
                            Navigator.pop(dialogContext);
                            await Future.delayed(const Duration(milliseconds: 300));
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Erreur lors de l\'ajout : $e'),
                                backgroundColor: const Color(0xFFF43F5E),
                              ),
                            );
                          }
                        }
                      },
                child: const Text('Ajouter', style: TextStyle(color: Colors.white)),
              ),
            ],
          );
        },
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
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF182234) : Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: isDark ? Colors.white : Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Tous les Projets',
          style: TextStyle(
            fontFamily: 'Space Grotesk',
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: isDark ? Colors.white : Colors.black,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: isDark ? Colors.white : Colors.black),
            onPressed: _chargerObjectifs,
          ),
        ],
      ),
      body: SafeArea(
        child: _chargement
            ? const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF0d59f2)),
                ),
              )
            : _erreur != null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 64,
                          color: Colors.grey.shade600,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Erreur de chargement',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: _chargerObjectifs,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0d59f2),
                          ),
                          child: const Text('Réessayer'),
                        ),
                      ],
                    ),
                  )
                : _objectifs.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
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
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Créez votre premier objectif',
                              style: TextStyle(
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _chargerObjectifs,
                        color: const Color(0xFF0d59f2),
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _objectifs.length,
                          itemBuilder: (context, index) {
                            final objectif = _objectifs[index];
                            final montantCible = (objectif['montantCible'] as num).toDouble();
                            final montantActuel = (objectif['montantActuel'] as num?)?.toDouble() ?? 0.0;
                            final progress = montantCible > 0 ? montantActuel / montantCible : 0.0;

                            return _buildProjectCard(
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
                          },
                        ),
                      ),
      ),
    );
  }

  Widget _buildProjectCard(BuildContext context, {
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
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF182234) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: isDark ? Colors.white10 : Colors.grey.shade200.withValues(alpha:0.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha:0.07),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha:0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, color: color, size: 32),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${CurrencyHelper.formatAmount(montantActuel, devise)} / ${CurrencyHelper.formatAmount(montantCible, devise)}',
                        style: TextStyle(
                          color: isDark ? const Color(0xFF90a4cb) : Colors.grey[700],
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${(progress * 100).round()}%',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.white10,
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.schedule, color: color, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      daysLeft,
                      style: TextStyle(
                        color: isDark ? const Color(0xFF90a4cb) : Colors.grey[700],
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0d59f2),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    elevation: 0,
                  ),
                  onPressed: progress >= 1.0 ? null : () => _ajouterContribution(objectifId, title),
                  child: Text(
                    progress >= 1.0 ? 'Atteint' : 'Ajouter',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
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


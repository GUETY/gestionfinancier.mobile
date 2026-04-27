import 'package:flutter/foundation.dart';
import '../services/api_service.dart';

class DashboardProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  bool _chargement = false;
  String? _erreur;
  Map<String, dynamic>? _statistiques;
  List<dynamic>? _transactions;
  List<dynamic>? _categories;
  Map<String, dynamic>? _utilisateur;

  bool get chargement => _chargement;
  String? get erreur => _erreur;
  Map<String, dynamic>? get statistiques => _statistiques;
  List<dynamic>? get transactions => _transactions;
  List<dynamic>? get categories => _categories;
  Map<String, dynamic>? get utilisateur => _utilisateur;

  double get soldeTotal {
    if (_statistiques == null) return 0.0;
    return (_statistiques!['solde'] ?? 0).toDouble();
  }

  double get totalRevenus {
    if (_statistiques == null) return 0.0;
    return (_statistiques!['totalRevenus'] ?? 0).toDouble();
  }

  double get totalDepenses {
    if (_statistiques == null) return 0.0;
    return (_statistiques!['totalDepenses'] ?? 0).toDouble();
  }

  Future<void> chargerDonneesDashboard() async {
    _chargement = true;
    _erreur = null;
    notifyListeners();

    try {
      // Charger en parallèle les données nécessaires
      final results = await Future.wait([
        _apiService.obtenirProfil(),
        _apiService.obtenirStatistiques(),
        _apiService.obtenirTransactions(limite: 10), // Limite réduite pour accélérer
        _apiService.obtenirCategories(),
      ]);

      _utilisateur = results[0] as Map<String, dynamic>?;
      // Correction : lire le champ 'statistiques' retourné par l'API
      _statistiques = (results[1] as Map<String, dynamic>)['statistiques'] as Map<String, dynamic>?;
      
      final transactionsData = results[2] as Map<String, dynamic>?;
      _transactions = transactionsData?['transactions'] as List<dynamic>?;
      
      _categories = results[3] as List<dynamic>?;

      _chargement = false;
      notifyListeners();
    } catch (e) {
      _erreur = e.toString();
      _chargement = false;
      notifyListeners();
    }
  }

  Future<void> rafraichir() async {
    await chargerDonneesDashboard();
  }

  void vider() {
    _statistiques = null;
    _transactions = null;
    _categories = null;
    _utilisateur = null;
    _erreur = null;
    notifyListeners();
  }
}



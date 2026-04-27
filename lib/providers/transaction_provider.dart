import 'package:flutter/foundation.dart';
import '../services/api_service.dart';

class TransactionProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  bool _chargement = false;
  String? _erreur;
  List<dynamic> _transactions = [];
  List<dynamic> _categories = [];
  Map<String, dynamic>? _derniereNotificationCreee;

  bool get chargement => _chargement;
  String? get erreur => _erreur;
  List<dynamic> get transactions => _transactions;
  List<dynamic> get categories => _categories;
  Map<String, dynamic>? get derniereNotificationCreee => _derniereNotificationCreee;

  Future<void> chargerTransactions({
    String? type,
    String? categorie,
    int? limite,
  }) async {
    _chargement = true;
    _erreur = null;
    notifyListeners();

    try {
      final Map<String, String> params = {};
      if (type != null) params['type'] = type;
      if (categorie != null) params['categorie'] = categorie;
      if (limite != null) params['limite'] = limite.toString();

      final response = await _apiService.obtenirTransactions(
        type: type,
        categorie: categorie,
        limite: limite,
      );

      _transactions = response['transactions'] ?? [];
      _chargement = false;
      notifyListeners();
    } catch (e) {
      _erreur = e.toString();
      _chargement = false;
      notifyListeners();
    }
  }

  Future<void> chargerCategories({String? type}) async {
    try {
      _categories = await _apiService.obtenirCategories(type: type);
      notifyListeners();
    } catch (e) {
      _erreur = e.toString();
      notifyListeners();
    }
  }

  Future<bool> creerTransaction({
    required String type,
    required double montant,
    required String categorieId,
    String? description,
    DateTime? date,
    String? methodePaiement,
    bool? recurrente,
  }) async {
    _chargement = true;
    _erreur = null;
    notifyListeners();

    try {
      final response = await _apiService.creerTransaction(
        type: type,
        montant: montant,
        categorieId: categorieId,
        description: description,
        date: date,
        methodePaiement: methodePaiement,
        recurrente: recurrente,
      );

      _derniereNotificationCreee = response['notification'] as Map<String, dynamic>?;

      _chargement = false;
      notifyListeners();
      
      // Recharger les transactions après création
      await chargerTransactions();
      
      return true;
    } catch (e) {
      _erreur = e.toString();
      _chargement = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> supprimerTransaction(String transactionId) async {
    try {
      await _apiService.supprimerTransaction(transactionId);
      
      // Retirer de la liste locale
      _transactions.removeWhere((t) => t['_id'] == transactionId);
      notifyListeners();
      
      return true;
    } catch (e) {
      _erreur = e.toString();
      notifyListeners();
      return false;
    }
  }

  void vider() {
    _transactions = [];
    _categories = [];
    _erreur = null;
    notifyListeners();
  }
}



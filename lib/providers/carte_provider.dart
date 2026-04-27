import 'package:flutter/foundation.dart';
import '../services/api_service.dart';

class CarteProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  bool _chargement = false;
  String? _erreur;
  List<dynamic> _cartes = [];

  bool get chargement => _chargement;
  String? get erreur => _erreur;
  List<dynamic> get cartes => _cartes;

  double get soldeTotal {
    return _cartes.fold(0.0, (sum, carte) => sum + (carte['solde'] ?? 0.0));
  }

  Future<void> chargerCartes() async {
    _chargement = true;
    _erreur = null;
    notifyListeners();

    try {
      _cartes = await _apiService.obtenirCartes();
      _chargement = false;
      notifyListeners();
    } catch (e) {
      _erreur = e.toString();
      _chargement = false;
      notifyListeners();
    }
  }

  Future<bool> creerCarte({
    required String type,
    required String nom,
    String? numero,
    double? solde,
    String? couleur,
    bool? cartePrincipale,
  }) async {
    _chargement = true;
    _erreur = null;
    notifyListeners();

    try {
      await _apiService.creerCarte(
        type: type,
        nom: nom,
        numero: numero,
        solde: solde,
        couleur: couleur,
        cartePrincipale: cartePrincipale,
      );

      _chargement = false;
      notifyListeners();
      
      // Recharger les cartes
      await chargerCartes();
      
      return true;
    } catch (e) {
      _erreur = e.toString();
      _chargement = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> supprimerCarte(String carteId) async {
    try {
      await _apiService.supprimerCarte(carteId);
      
      // Retirer de la liste locale
      _cartes.removeWhere((c) => c['_id'] == carteId);
      notifyListeners();
      
      return true;
    } catch (e) {
      _erreur = e.toString();
      notifyListeners();
      return false;
    }
  }

  void vider() {
    _cartes = [];
    _erreur = null;
    notifyListeners();
  }
}



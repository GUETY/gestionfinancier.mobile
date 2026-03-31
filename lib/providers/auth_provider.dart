import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../services/google_sign_in_service.dart';
import '../services/facebook_auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  final GoogleSignInService _googleSignInService = GoogleSignInService();
  final FacebookAuthService _facebookAuthService = FacebookAuthService();
  AuthProvider() {
    // Initialiser GoogleSignIn au démarrage (non-bloquant)
    _googleSignInService.initialize();
  }
  
  Map<String, dynamic>? _utilisateur;
  bool _estConnecte = false;
  bool _chargement = false;
  String? _erreur;

  Map<String, dynamic>? get utilisateur => _utilisateur;
  bool get estConnecte => _estConnecte;
  bool get chargement => _chargement;
  String? get erreur => _erreur;

  /// Vérifier l'état de connexion au démarrage
  Future<void> verifierConnexion() async {
    _chargement = true;
    notifyListeners();

    try {
      _estConnecte = await _apiService.estConnecte();
      
      if (_estConnecte) {
        // Récupérer les informations du profil
        final response = await _apiService.obtenirProfil();
        _utilisateur = response['utilisateur'];
      }
    } catch (e) {
      _estConnecte = false;
      _utilisateur = null;
    } finally {
      _chargement = false;
      notifyListeners();
    }
  }

  /// Inscription
  Future<bool> inscription({
    required String nom,
    required String prenom,
    required String email,
    required String motDePasse,
    String? telephone,
  }) async {
    _chargement = true;
    _erreur = null;
    notifyListeners();

    try {
      final response = await _apiService.inscription(
        nom: nom,
        prenom: prenom,
        email: email,
        motDePasse: motDePasse,
        telephone: telephone,
      );

      _utilisateur = response['utilisateur'];
      _estConnecte = true;
      _chargement = false;
      notifyListeners();
      return true;
    } catch (e) {
      _erreur = e.toString().replaceAll('Exception: ', '');
      _chargement = false;
      notifyListeners();
      return false;
    }
  }

  /// Connexion
  Future<bool> connexion({
    required String email,
    required String motDePasse,
  }) async {
    _chargement = true;
    _erreur = null;
    notifyListeners();

    try {
      final response = await _apiService.connexion(
        email: email,
        motDePasse: motDePasse,
      );

      _utilisateur = response['utilisateur'];
      _estConnecte = true;
      _chargement = false;
      notifyListeners();
      return true;
    } catch (e) {
      _erreur = e.toString().replaceAll('Exception: ', '');
      _chargement = false;
      notifyListeners();
      return false;
    }
  }

  /// Déconnexion
  Future<void> deconnexion() async {
    await _apiService.deconnexion();
    await _googleSignInService.signOut();
    await _facebookAuthService.signOut();
    _utilisateur = null;
    _estConnecte = false;
    notifyListeners();
  }

  /// Connexion avec Google
  Future<bool> connexionAvecGoogle() async {
    _chargement = true;
    _erreur = null;
    notifyListeners();

    try {
      final googleAccount = await _googleSignInService.signIn();
      
      if (googleAccount == null) {
        _erreur = 'Connexion Google annulée';
        _chargement = false;
        notifyListeners();
        return false;
      }

      // Récupérer les informations de l'utilisateur Google
      final googleAuth = await googleAccount.authentication;
      final idToken = googleAuth.idToken;

      if (idToken == null) {
        _erreur = 'Impossible de récupérer le token Google';
        _chargement = false;
        notifyListeners();
        return false;
      }

      // Envoyer le token Google au backend pour authentification
      final response = await _apiService.connexionGoogle(
        idToken: idToken,
        email: googleAccount.email,
        nom: googleAccount.displayName ?? '',
        photoUrl: googleAccount.photoUrl,
      );

      _utilisateur = response['utilisateur'];
      _estConnecte = true;
      _chargement = false;
      notifyListeners();
      return true;
    } catch (e) {
      _erreur = e.toString().replaceAll('Exception: ', '');
      _chargement = false;
      notifyListeners();
      return false;
    }
  }

  /// Connexion avec Facebook
  Future<bool> connexionAvecFacebook() async {
    _chargement = true;
    _erreur = null;
    notifyListeners();

    try {
      final fbUser = await _facebookAuthService.signIn();

      if (fbUser == null) {
        _erreur = 'Connexion Facebook annulée';
        _chargement = false;
        notifyListeners();
        return false;
      }

      final accessToken = fbUser['accessToken'] as String?;
      final email = fbUser['email'] as String? ?? '';
      final name = fbUser['name'] as String? ?? '';
      final photo = (fbUser['picture'] is Map) ? (fbUser['picture']['data']?['url'] as String?) : null;

      if (accessToken == null) {
        _erreur = 'Impossible de récupérer le token Facebook';
        _chargement = false;
        notifyListeners();
        return false;
      }

      // Envoyer le token Facebook au backend pour authentification
      final response = await _apiService.connexionFacebook(
        accessToken: accessToken,
        email: email,
        nom: name,
        photoUrl: photo,
      );

      _utilisateur = response['utilisateur'];
      _estConnecte = true;
      _chargement = false;
      notifyListeners();
      return true;
    } catch (e) {
      _erreur = e.toString().replaceAll('Exception: ', '');
      _chargement = false;
      notifyListeners();
      return false;
    }
  }

  /// Effacer les erreurs
  void effacerErreur() {
    _erreur = null;
    notifyListeners();
  }
}

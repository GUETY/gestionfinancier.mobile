import 'dart:convert';
import 'dart:async';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'api_config.dart';
  
class ApiService {
  Future<http.Response> _postWithFallback({
    required String path,
    required Map<String, String> headers,
    required String body,
  }) async {
    final candidates = <String>{
      ApiConfig.baseUrl,
      ...ApiConfig.fallbackBaseUrls,
    }.toList();

    Exception? lastError;

    for (final baseUrl in candidates) {
      final url = Uri.parse('$baseUrl$path');
      try {
        print('🌐 Tentative API: $url');
        final response = await http
            .post(url, headers: headers, body: body)
            .timeout(ApiConfig.timeout);
        return response;
      } on TimeoutException {
        lastError = Exception('Timeout sur $baseUrl');
        print('⏱️ Timeout sur $baseUrl');
      } on SocketException {
        lastError = Exception('Serveur injoignable sur $baseUrl');
        print('📡 Serveur injoignable sur $baseUrl');
      }
    }

    throw lastError ?? Exception('Aucun serveur backend joignable');
  }

  /// Réinitialiser le mot de passe avec le token reçu par email
  Future<void> reinitialiserMotDePasse({required String token, required String nouveauMotDePasse}) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/api/auth/reinitialiser-mot-de-passe/$token');
    final headers = await _getHeaders();
    final body = json.encode({'nouveauMotDePasse': nouveauMotDePasse});
    final response = await http.post(url, headers: headers, body: body).timeout(ApiConfig.timeout);
    _handleResponse(response);
  }
  /// Demander la réinitialisation du mot de passe (envoi d'email)
  Future<Map<String, dynamic>> demanderReinitialisationMotDePasse(String email) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/api/auth/mot-de-passe-oublie');
    final headers = await _getHeaders();
    final body = json.encode({'email': email});
    final response = await http.post(url, headers: headers, body: body).timeout(ApiConfig.timeout);
    return _handleResponse(response);
  }
  // Récupérer le token stocké
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  // Méthode publique pour récupérer le token
  Future<String?> getToken() async {
    return _getToken();
  }

  // Sauvegarder le token
  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  // Supprimer le token
  Future<void> _deleteToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  // Headers avec authentification
  Future<Map<String, String>> _getHeaders({bool requiresAuth = false}) async {
    final headers = {
      'Content-Type': 'application/json',
    };

    if (requiresAuth) {
      final token = await _getToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  // Gestion des erreurs
  dynamic _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return json.decode(response.body);
    } else {
      final error = json.decode(response.body);
      throw Exception(error['message'] ?? 'Erreur serveur');
    }
  }

  // ==================== AUTHENTIFICATION ====================

  /// Inscription d'un nouvel utilisateur
  Future<Map<String, dynamic>> inscription({
    required String nom,
    required String prenom,
    required String email,
    required String motDePasse,
    String? telephone,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.inscription}');
    final headers = await _getHeaders();

    final body = json.encode({
      'nom': nom,
      'prenom': prenom,
      'email': email,
      'motDePasse': motDePasse,
      if (telephone != null) 'telephone': telephone,
    });

    final response = await http
        .post(url, headers: headers, body: body)
        .timeout(ApiConfig.timeout);

    final data = _handleResponse(response);

    // Sauvegarder le token
    if (data['token'] != null) {
      await _saveToken(data['token']);
    }

    return data;
  }

  /// Connexion d'un utilisateur
  Future<Map<String, dynamic>> connexion({
    required String email,
    required String motDePasse,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.connexion}');
    final headers = await _getHeaders();

    final body = json.encode({
      'email': email,
      'motDePasse': motDePasse,
    });

    final response = await http
        .post(url, headers: headers, body: body)
        .timeout(ApiConfig.timeout);

    final data = _handleResponse(response);

    // Sauvegarder le token
    if (data['token'] != null) {
      await _saveToken(data['token']);
    }

    return data;
  }

  /// Déconnexion
  Future<void> deconnexion() async {
    await _deleteToken();
  }

  /// Envoyer un message de contact au support
  Future<Map<String, dynamic>> envoyerMessageContact({
    required String sujet,
    required String message,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/api/support/contact');
    final headers = await _getHeaders(requiresAuth: true);

    final body = json.encode({
      'sujet': sujet,
      'message': message,
    });

    final response = await http
        .post(url, headers: headers, body: body)
        .timeout(ApiConfig.timeout);

    return _handleResponse(response);
  }

  /// Modifier le mot de passe de l'utilisateur connecté
  Future<Map<String, dynamic>> modifierMotDePasse({
    required String motDePasseActuel,
    required String nouveauMotDePasse,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/api/auth/modifier-mot-de-passe');
    final headers = await _getHeaders(requiresAuth: true);

    final body = json.encode({
      'motDePasseActuel': motDePasseActuel,
      'nouveauMotDePasse': nouveauMotDePasse,
    });

    final response = await http
        .put(url, headers: headers, body: body)
        .timeout(ApiConfig.timeout);

    final data = _handleResponse(response);

    // Mettre à jour le token JWT renvoyé par le backend
    if (data['token'] != null) {
      await _saveToken(data['token']);
    }

    return data;
  }

  /// Connexion avec Google
  Future<Map<String, dynamic>> connexionGoogle({
    required String idToken,
    required String email,
    required String nom,
    String? photoUrl,
  }) async {
    try {
      final headers = await _getHeaders();

      final body = json.encode({
        'idToken': idToken,
        'email': email,
        'nom': nom,
        'photoUrl': photoUrl,
      });

      print('📤 Envoi de la requête Google...');
      final response = await _postWithFallback(
        path: '/api/auth/google',
        headers: headers,
        body: body,
      );

      print('✅ Réponse reçue - Status: ${response.statusCode}');
      final data = _handleResponse(response);

      // Sauvegarder le token
      if (data['token'] != null) {
        await _saveToken(data['token']);
      }

      print('🎉 Connexion Google réussie!');
      return data;
    } on TimeoutException {
      // Gérer proprement le timeout pour éviter le message brut TimeoutException
      print('⏱️ Timeout connexion Google (> ${ApiConfig.timeout.inSeconds}s)');
      throw Exception(
        'Le serveur ne répond pas à temps. Vérifiez que le backend est lancé puis réessayez.',
      );
    } catch (e) {
      print('❌ Erreur connexion Google: $e');
      throw Exception(
        'Impossible de joindre le serveur de connexion Google. Vérifiez l\'URL API et votre réseau.',
      );
    }
  }

  /// Connexion avec Facebook
  Future<Map<String, dynamic>> connexionFacebook({
    required String accessToken,
    required String email,
    required String nom,
    String? photoUrl,
  }) async {
    try {
      final url = Uri.parse('${ApiConfig.baseUrl}/api/auth/facebook');
      print('🌐 Connexion Facebook - URL: $url');
      final headers = await _getHeaders();

      final body = json.encode({
        'accessToken': accessToken,
        'email': email,
        'nom': nom,
        'photoUrl': photoUrl,
      });

      final response = await http
          .post(url, headers: headers, body: body)
          .timeout(ApiConfig.timeout);

      final data = _handleResponse(response);

      if (data['token'] != null) {
        await _saveToken(data['token']);
      }

      return data;
    } catch (e) {
      print('❌ Erreur connexion Facebook: $e');
      rethrow;
    }
  }

  /// Obtenir le profil de l'utilisateur connecté
  Future<Map<String, dynamic>> obtenirProfil() async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.profil}');
    final headers = await _getHeaders(requiresAuth: true);

    final response =
        await http.get(url, headers: headers).timeout(ApiConfig.timeout);

    return _handleResponse(response);
  }

  // ==================== CATÉGORIES ====================

  /// Récupérer toutes les catégories
  Future<List<dynamic>> obtenirCategories({String? type}) async {
    var url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.categories}');
    
    if (type != null) {
      url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.categories}?type=$type');
    }

    final headers = await _getHeaders(requiresAuth: true);

    final response =
        await http.get(url, headers: headers).timeout(ApiConfig.timeout);

    final data = _handleResponse(response);
    return data['categories'] ?? [];
  }

  // ==================== TRANSACTIONS ====================

  /// Créer une nouvelle transaction
  Future<Map<String, dynamic>> creerTransaction({
    required String type,
    required double montant,
    required String categorieId,
    String? description,
    DateTime? date,
    String? methodePaiement,
    bool? recurrente,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.transactions}');
    final headers = await _getHeaders(requiresAuth: true);

    final body = json.encode({
      'type': type,
      'montant': montant,
      'categorie': categorieId,
      'titre': description ?? (type == 'depense' ? 'Dépense' : 'Revenu'), // titre requis par le backend
      if (description != null) 'description': description,
      if (date != null) 'date': date.toIso8601String(),
      if (methodePaiement != null) 'methodePaiement': methodePaiement,
      if (recurrente != null) 'recurrente': {
        'actif': recurrente,
      },
    });

    final response = await http
        .post(url, headers: headers, body: body)
        .timeout(ApiConfig.timeout);

    return _handleResponse(response);
  }

  /// Récupérer toutes les transactions
  Future<Map<String, dynamic>> obtenirTransactions({
    String? type,
    String? categorie,
    String? dateDebut,
    String? dateFin,
    int? limite,
    int page = 1,
  }) async {
    var queryParams = <String, String>{
      'page': page.toString(),
    };
    
    if (limite != null) queryParams['limite'] = limite.toString();
    if (type != null) queryParams['type'] = type;
    if (categorie != null) queryParams['categorie'] = categorie;
    if (dateDebut != null) queryParams['dateDebut'] = dateDebut;
    if (dateFin != null) queryParams['dateFin'] = dateFin;

    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.transactions}')
        .replace(queryParameters: queryParams);

    final headers = await _getHeaders(requiresAuth: true);

    final response =
        await http.get(url, headers: headers).timeout(ApiConfig.timeout);

    return _handleResponse(response);
  }

  /// Obtenir les statistiques
  Future<Map<String, dynamic>> obtenirStatistiques({String periode = 'mois'}) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.statistiques}?periode=$periode');
    final headers = await _getHeaders(requiresAuth: true);

    final response =
        await http.get(url, headers: headers).timeout(ApiConfig.timeout);

    return _handleResponse(response);
  }

  /// Supprimer une transaction
  Future<void> supprimerTransaction(String id) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.transactions}/$id');
    final headers = await _getHeaders(requiresAuth: true);

    final response =
        await http.delete(url, headers: headers).timeout(ApiConfig.timeout);

    _handleResponse(response);
  }

  // ==================== BUDGETS ====================

  /// Créer un nouveau budget
  Future<Map<String, dynamic>> creerBudget({
    required String nom,
    required String categorie,
    required double montantPrevu,
    required String dateDebut,
    required String dateFin,
    String? description,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.budgets}');
    final headers = await _getHeaders(requiresAuth: true);

    final body = json.encode({
      'nom': nom,
      'categorie': categorie,
      'montantPrevu': montantPrevu,
      'dateDebut': dateDebut,
      'dateFin': dateFin,
      if (description != null) 'description': description,
    });

    final response = await http
        .post(url, headers: headers, body: body)
        .timeout(ApiConfig.timeout);

    return _handleResponse(response);
  }

  /// Récupérer tous les budgets
  Future<List<dynamic>> obtenirBudgets({bool? actif, String? statut}) async {
    var queryParams = <String, String>{};
    if (actif != null) queryParams['actif'] = actif.toString();
    if (statut != null) queryParams['statut'] = statut;

    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.budgets}')
        .replace(queryParameters: queryParams);

    final headers = await _getHeaders(requiresAuth: true);

    final response =
        await http.get(url, headers: headers).timeout(ApiConfig.timeout);

    final data = _handleResponse(response);
    return data['budgets'] ?? [];
  }

  // ==================== CARTES ====================

  /// Récupérer toutes les cartes
  Future<List<dynamic>> obtenirCartes() async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.cartes}');
    final headers = await _getHeaders(requiresAuth: true);

    final response =
        await http.get(url, headers: headers).timeout(ApiConfig.timeout);

    final data = _handleResponse(response);
    return data['cartes'] ?? [];
  }

  // ==================== NOTIFICATIONS ====================

  /// Récupérer toutes les notifications
  Future<List<dynamic>> obtenirNotifications({
    bool? lue,
    int page = 1,
    int limit = 20,
  }) async {
    var queryParams = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
    };

    if (lue != null) queryParams['lue'] = lue.toString();

    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.notifications}')
        .replace(queryParameters: queryParams);

    final headers = await _getHeaders(requiresAuth: true);

    final response =
        await http.get(url, headers: headers).timeout(ApiConfig.timeout);

    final data = _handleResponse(response);
    return data['notifications'] ?? [];
  }

  /// Marquer une notification comme lue
  Future<void> marquerNotificationLue(String id) async {
    final url =
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.notifications}/$id/lue');
    final headers = await _getHeaders(requiresAuth: true);

    final response =
        await http.put(url, headers: headers).timeout(ApiConfig.timeout);

    _handleResponse(response);
  }

  /// Supprimer une notification
  Future<void> supprimerNotification(String id) async {
    final url =
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.notifications}/$id');
    final headers = await _getHeaders(requiresAuth: true);

    final response =
        await http.delete(url, headers: headers).timeout(ApiConfig.timeout);

    _handleResponse(response);
  }

  /// Marquer toutes les notifications comme lues
  Future<void> marquerToutesNotificationsLues() async {
    final url =
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.notifications}/tout-marquer-lue');
    final headers = await _getHeaders(requiresAuth: true);

    final response =
        await http.put(url, headers: headers).timeout(ApiConfig.timeout);

    _handleResponse(response);
  }

  /// Créer une nouvelle carte
  Future<Map<String, dynamic>> creerCarte({
    required String type,
    required String nom,
    String? numero,
    double? solde,
    String? couleur,
    bool? cartePrincipale,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.cartes}');
    final headers = await _getHeaders(requiresAuth: true);

    final body = json.encode({
      'type': type,
      'nom': nom,
      if (numero != null) 'numero': numero,
      if (solde != null) 'solde': solde,
      if (couleur != null) 'couleur': couleur,
      if (cartePrincipale != null) 'cartePrincipale': cartePrincipale,
    });

    final response = await http
        .post(url, headers: headers, body: body)
        .timeout(ApiConfig.timeout);

    return _handleResponse(response);
  }

  /// Supprimer une carte
  Future<void> supprimerCarte(String id) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.cartes}/$id');
    final headers = await _getHeaders(requiresAuth: true);

    final response =
        await http.delete(url, headers: headers).timeout(ApiConfig.timeout);

    _handleResponse(response);
  }

  // ==================== OBJECTIFS D'ÉPARGNE ====================

  /// Récupérer tous les objectifs d'épargne
  Future<List<dynamic>> obtenirObjectifs({String? statut}) async {
    var queryParams = <String, String>{};
    if (statut != null) queryParams['statut'] = statut;

    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.objectifs}')
        .replace(queryParameters: queryParams);

    final headers = await _getHeaders(requiresAuth: true);

    final response =
        await http.get(url, headers: headers).timeout(ApiConfig.timeout);

    final data = _handleResponse(response);
    // Robustesse : accepte plusieurs formats de réponse
    if (data is List) return data;
    if (data['objectifs'] != null) return data['objectifs'];
    if (data['data'] != null && data['data'] is List) return data['data'];
    return [];
  }

  /// Créer un nouvel objectif d'épargne
  Future<Map<String, dynamic>> creerObjectif({
    required String nom,
    required double montantCible,
    String? description,
    String? categorie,
    String? dateEcheance,
    String? icone,
    String? couleur,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.objectifs}');
    final headers = await _getHeaders(requiresAuth: true);

    final body = json.encode({
      'nom': nom,
      'montantCible': montantCible,
      if (description != null) 'description': description,
      if (categorie != null) 'categorie': categorie,
      if (dateEcheance != null) 'dateEcheance': dateEcheance,
      if (icone != null) 'icone': icone,
      if (couleur != null) 'couleur': couleur,
    });

    final response = await http
        .post(url, headers: headers, body: body)
        .timeout(ApiConfig.timeout);

    return _handleResponse(response);
  }

  /// Ajouter une contribution à un objectif
  Future<Map<String, dynamic>> ajouterContributionObjectif(
    String objectifId,
    double montant,
    String? note,
  ) async {
    final url = Uri.parse(
      '${ApiConfig.baseUrl}${ApiConfig.objectifs}/$objectifId/contributions');
    final headers = await _getHeaders(requiresAuth: true);

    final body = json.encode({
      'montant': montant,
      if (note != null) 'note': note,
    });

    final response = await http
        .post(url, headers: headers, body: body)
        .timeout(ApiConfig.timeout);

    return _handleResponse(response);
  }

  /// Supprimer un objectif
  Future<void> supprimerObjectif(String id) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.objectifs}/$id');
    final headers = await _getHeaders(requiresAuth: true);

    final response =
        await http.delete(url, headers: headers).timeout(ApiConfig.timeout);

    _handleResponse(response);
  }

  // ==================== VÉRIFIER SI CONNECTÉ ====================

  /// Vérifier si l'utilisateur est connecté
  Future<bool> estConnecte() async {
    final token = await _getToken();
    return token != null;
  }
}

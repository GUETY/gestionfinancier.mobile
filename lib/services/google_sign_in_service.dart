import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class GoogleSignInService {
  // ID client Web (si nécessaire pour le Web)
  static const String _webClientId =
      '697086972968-l00pgpu3uefu7hnv3bfo3jg41aagr894.apps.googleusercontent.com';

  final GoogleSignIn _signIn = GoogleSignIn.instance;
  GoogleSignInAccount? _currentUser;

  /// Initialise le gestionnaire Google Sign-In (appeler au démarrage)
  Future<void> initialize({String? clientId, String? serverClientId}) async {
    try {
      // If running on Android, ensure serverClientId is provided (use web client ID by default)
      final effectiveServerClientId = serverClientId ?? (!kIsWeb ? _webClientId : null);
      final effectiveClientId = clientId ?? (kIsWeb ? _webClientId : null);
      debugPrint('GoogleSignInService: initialize() clientId=$effectiveClientId serverClientId=$effectiveServerClientId');
      await _signIn.initialize(
        clientId: effectiveClientId,
        serverClientId: effectiveServerClientId,
      );

      _signIn.authenticationEvents.listen((event) {
        debugPrint('GoogleSignInService: authentication event -> ${event.runtimeType}');
        if (event is GoogleSignInAuthenticationEventSignIn) {
          _currentUser = event.user;
          debugPrint('GoogleSignInService: event sign-in user=${_currentUser?.email}');
        } else if (event is GoogleSignInAuthenticationEventSignOut) {
          _currentUser = null;
          debugPrint('GoogleSignInService: event sign-out');
        }
      });

      // Essayer une connexion légère si possible
      try {
        debugPrint('GoogleSignInService: attempting lightweight authentication');
        _currentUser = await _signIn.attemptLightweightAuthentication();
        debugPrint('GoogleSignInService: lightweight result user=${_currentUser?.email}');
      } catch (e) {
        debugPrint('GoogleSignInService: lightweight authentication error: $e');
      }
    } catch (e) {
      debugPrint('Erreur initialisation GoogleSignIn: $e');
    }
  }

  /// Tente une connexion légère (silent)
  Future<GoogleSignInAccount?> attemptLightweight() async {
    try {
      debugPrint('GoogleSignInService: attemptLightweight() start');
      final account = await _signIn.attemptLightweightAuthentication();
      _currentUser = account;
      debugPrint('GoogleSignInService: attemptLightweight() result=${account?.email}');
      return account;
    } catch (e) {
      debugPrint('Erreur attemptLightweight: $e');
      return null;
    }
  }

  /// Compatibilité : méthode simple pour déclencher une connexion interactive
  Future<GoogleSignInAccount?> signIn() async {
    try {
      // Ensure initialize called with serverClientId on Android to avoid clientConfigurationError
      try {
        if (!kIsWeb) {
          await _signIn.initialize(serverClientId: _webClientId);
          debugPrint('GoogleSignInService: ensured initialize on Android with serverClientId=$_webClientId');
        } else {
          await _signIn.initialize(clientId: _webClientId);
          debugPrint('GoogleSignInService: ensured initialize on Web with clientId=$_webClientId');
        }
      } catch (e) {
        debugPrint('GoogleSignInService: ensure-initialize failed: $e');
      }
      // Prefer interactive authenticate when available
      if (_signIn.supportsAuthenticate()) {
        try {
          final acc = await authenticate();
          if (acc != null) return acc;
        } catch (e) {
          debugPrint('authenticate failed: $e');
        }
      }
      // Fallback to lightweight authentication
      try {
        final acc = await attemptLightweight();
        if (acc != null) return acc;
      } catch (e) {
        debugPrint('attemptLightweight failed: $e');
      }
      return null;
    } catch (e) {
      debugPrint('Erreur signIn wrapper: $e');
      return null;
    }
  }

  /// Compatibilité : tentative silencieuse
  Future<GoogleSignInAccount?> signInSilently() async {
    return await attemptLightweight();
  }

  /// Démarre un flux d'authentification interactif (doit être appelé depuis un
  /// événement utilisateur si requis sur la plateforme)
  Future<GoogleSignInAccount?> authenticate({List<String> scopeHint = const <String>[]}) async {
    try {
      debugPrint('GoogleSignInService: authenticate() called scopeHint=$scopeHint');
      final account = await _signIn.authenticate(scopeHint: scopeHint);
      _currentUser = account;
      debugPrint('GoogleSignInService: authenticate() result=${account.email}');
      return account;
    } catch (e) {
      debugPrint('Erreur authenticate: $e');
      return null;
    }
  }

  bool supportsAuthenticate() => _signIn.supportsAuthenticate();

  /// Déconnexion
  Future<void> signOut() async {
    try {
      debugPrint('GoogleSignInService: signOut() called');
      await _signIn.signOut();
      _currentUser = null;
      debugPrint('GoogleSignInService: signOut() completed');
    } catch (e) {
      debugPrint('Erreur lors de la déconnexion Google: $e');
    }
  }

  /// Révoquer l'accès
  Future<void> disconnect() async {
    try {
      debugPrint('GoogleSignInService: disconnect() called');
      await _signIn.disconnect();
      _currentUser = null;
      debugPrint('GoogleSignInService: disconnect() completed');
    } catch (e) {
      debugPrint('Erreur lors de la révocation d\'accès Google: $e');
    }
  }

  /// Vérifier si l'utilisateur est connecté
  Future<bool> isSignedIn() async {
    try {
      debugPrint('GoogleSignInService: isSignedIn() check');
      final acc = await _signIn.attemptLightweightAuthentication();
      _currentUser = acc;
      debugPrint('GoogleSignInService: isSignedIn result=${acc != null} user=${acc?.email}');
      return acc != null;
    } catch (_) {
      return false;
    }
  }

  /// Obtenir l'utilisateur actuellement connecté (peut être null)
  GoogleSignInAccount? get currentUser => _currentUser;
}



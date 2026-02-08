import 'package:google_sign_in/google_sign_in.dart';

class GoogleSignInService {
  // ID client Android (pour référence)
  static const String _androidClientId = '697086972968-danbji7mu0vqp3l1n6ug7ul9p484146b.apps.googleusercontent.com';
  
  // ID client Web (Server Client ID)
  static const String _webClientId = '697086972968-l00pgpu3uefu7hnv3bfo3jg41aagr894.apps.googleusercontent.com';
  
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
    // Pour Web, on utilise clientId
    clientId: _webClientId,
    // Pour Android, on utilise serverClientId
    serverClientId: _webClientId,
  );

  /// Se connecter avec Google
  Future<GoogleSignInAccount?> signIn() async {
    try {
      final account = await _googleSignIn.signIn();
      return account;
    } catch (error) {
      print('Erreur lors de la connexion Google: $error');
      return null;
    }
  }

  /// Se déconnecter de Google
  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
    } catch (error) {
      print('Erreur lors de la déconnexion Google: $error');
    }
  }

  /// Déconnecter et révoquer l'accès
  Future<void> disconnect() async {
    try {
      await _googleSignIn.disconnect();
    } catch (error) {
      print('Erreur lors de la révocation d\'accès Google: $error');
    }
  }

  /// Vérifier si l'utilisateur est connecté
  Future<bool> isSignedIn() async {
    return await _googleSignIn.isSignedIn();
  }

  /// Obtenir l'utilisateur actuellement connecté
  GoogleSignInAccount? get currentUser => _googleSignIn.currentUser;
}

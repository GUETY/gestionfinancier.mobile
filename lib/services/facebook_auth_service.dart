import 'package:flutter/foundation.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';

class FacebookAuthService {
  /// Démarre la connexion Facebook et retourne les données utilisateur si OK
  Future<Map<String, dynamic>?> signIn() async {
    try {
      final LoginResult result = await FacebookAuth.instance.login(
        permissions: ['email', 'public_profile'],
      );

      debugPrint('FacebookAuthService: login status=${result.status}');

      if (result.status == LoginStatus.success) {
        final accessToken = result.accessToken?.token;
        debugPrint('FacebookAuthService: accessToken=$accessToken');
        final userData = await FacebookAuth.instance.getUserData(
          fields: 'id,name,email,picture.width(200)',
        );
        // include token for backend
        userData['accessToken'] = accessToken;
        return userData;
      } else {
        debugPrint('FacebookAuthService: login not successful: ${result.message}');
        return null;
      }
    } catch (e) {
      debugPrint('FacebookAuthService: signIn error: $e');
      return null;
    }
  }

  /// Déconnexion
  Future<void> signOut() async {
    try {
      await FacebookAuth.instance.logOut();
      debugPrint('FacebookAuthService: logged out');
    } catch (e) {
      debugPrint('FacebookAuthService: signOut error: $e');
    }
  }

  /// Récupère l'utilisateur connecté (si disponible)
  Future<Map<String, dynamic>?> getUserData() async {
    try {
      final data = await FacebookAuth.instance.getUserData();
      return data;
    } catch (e) {
      debugPrint('FacebookAuthService: getUserData error: $e');
      return null;
    }
  }
}

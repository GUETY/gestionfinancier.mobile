import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:async';
import 'api_config.dart';
import 'package:flutter/foundation.dart';

class WakeUpService {
  static Future<void> wakeUpServer() async {
    debugPrint('⏳ Réveil du serveur en cours...');
    try {
      final response = await http
          .get(Uri.parse('${ApiConfig.baseUrl}/ping'))
          .timeout(const Duration(seconds: 60));
      if (response.statusCode == 200) {
        debugPrint('✅ Serveur réveillé !');
      }
    } catch (e) {
      // Erreur silencieuse (ne fait rien)
    }
  }
}

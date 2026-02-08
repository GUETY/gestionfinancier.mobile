import 'package:flutter/foundation.dart';
import '../services/api_service.dart';

class NotificationProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  bool _chargement = false;
  String? _erreur;
  List<dynamic> _notifications = [];

  bool get chargement => _chargement;
  String? get erreur => _erreur;
  List<dynamic> get notifications => _notifications;

  int get nombreNonLues {
    return _notifications.where((n) => n['lue'] == false).length;
  }

  Future<void> chargerNotifications() async {
    _chargement = true;
    _erreur = null;
    notifyListeners();

    try {
      _notifications = await _apiService.obtenirNotifications();
      _chargement = false;
      notifyListeners();
    } catch (e) {
      _erreur = e.toString();
      _chargement = false;
      notifyListeners();
    }
  }

  Future<bool> marquerCommeLue(String notificationId) async {
    try {
      await _apiService.marquerNotificationLue(notificationId);
      
      // Mettre à jour localement
      final index = _notifications.indexWhere((n) => n['_id'] == notificationId);
      if (index != -1) {
        _notifications[index]['lue'] = true;
        notifyListeners();
      }
      
      return true;
    } catch (e) {
      _erreur = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> supprimerNotification(String notificationId) async {
    try {
      await _apiService.supprimerNotification(notificationId);
      
      // Supprimer localement
      _notifications.removeWhere((n) => n['_id'] == notificationId);
      notifyListeners();
      
      return true;
    } catch (e) {
      _erreur = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> marquerToutesCommeLues() async {
    try {
      await _apiService.marquerToutesNotificationsLues();
      
      // Mettre à jour toutes les notifications localement
      for (var notification in _notifications) {
        notification['lue'] = true;
      }
      notifyListeners();
      
      return true;
    } catch (e) {
      _erreur = e.toString();
      notifyListeners();
      return false;
    }
  }

  void vider() {
    _notifications = [];
    _erreur = null;
    notifyListeners();
  }
}

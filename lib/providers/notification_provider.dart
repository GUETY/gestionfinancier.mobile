import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../utils/notification_helper.dart' as notifHelper;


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
      final notifs = await _apiService.obtenirNotifications();
      // Détecter si une notification d'objectif atteint non lue vient d'arriver
      final nouvelles = notifs.where((n) => n['type'] == 'objectif_atteint' && n['lue'] == false).toList();
      if (nouvelles.isNotEmpty) {
        // Import dynamique pour éviter erreur d'import cyclique
        // ignore: import_of_legacy_library_into_null_safe
        // ignore: unused_import
        for (var n in nouvelles) {
          notifHelper.NotificationHelper.showNotification(
            title: n['titre'] ?? 'Objectif atteint',
            body: n['message'] ?? '',
          );
        }
      }
      _notifications = notifs;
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

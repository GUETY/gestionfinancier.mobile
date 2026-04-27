import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../utils/notification_helper.dart' as notif_helper;


class NotificationProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  bool _chargement = false;
  String? _erreur;
  List<dynamic> _notifications = [];
  final Set<String> _notifsAfficheesSession = <String>{};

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
      // Détecter les nouvelles notifications importantes non lues
      final nouvelles = notifs.where((n) {
        final type = n['type'];
        final id = n['_id']?.toString();
        final nonLue = n['lue'] == false;
        if (id == null || !nonLue) return false;
        final pertinente = type == 'objectif_atteint' || type == 'transaction';
        if (!pertinente || _notifsAfficheesSession.contains(id)) return false;
        return true;
      }).toList();

      if (nouvelles.isNotEmpty) {
        for (var n in nouvelles) {
          final id = n['_id']?.toString();
          if (id != null) {
            _notifsAfficheesSession.add(id);
          }
          notif_helper.NotificationHelper.showNotification(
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

  void ajouterNotificationLocale(Map<String, dynamic> notification) {
    final id = notification['_id']?.toString();
    if (id != null && _notifications.any((n) => n['_id']?.toString() == id)) {
      return;
    }

    _notifications.insert(0, notification);
    notifyListeners();

    final notifId = notification['_id']?.toString();
    if (notifId != null) {
      _notifsAfficheesSession.add(notifId);
    }

    notif_helper.NotificationHelper.showNotification(
      title: notification['titre'] ?? 'Nouvelle notification',
      body: notification['message'] ?? '',
    );
  }

  void vider() {
    _notifications = [];
    _erreur = null;
    notifyListeners();
  }
}



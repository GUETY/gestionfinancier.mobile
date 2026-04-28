class ApiConfig {
  // URL de base de l'API
  // Pour Android/iOS : utilisez l'IP locale de votre PC
  // Pour Web : utilisez localhost
  static const String baseUrl = 'https://gestion-financier-backend.onrender.com';

  // URLs de secours selon l'environnement (émulateur Android, local)
  static const List<String> fallbackBaseUrls = [
    'https://gestion-financier-backend.onrender.com',
  ];
  
  // Endpoints d'authentification
  static const String inscription = '/api/auth/inscription';
  static const String connexion = '/api/auth/connexion';
  static const String profil = '/api/auth/profil';
  
  // Endpoints des ressources
  static const String categories = '/api/categories';
  static const String transactions = '/api/transactions';
  static const String budgets = '/api/budgets';
  static const String cartes = '/api/cartes';
  static const String objectifs = '/api/objectifs';
  static const String notifications = '/api/notifications';
  static const String utilisateurs = '/api/utilisateurs';
  
  // Endpoints spécifiques
  static const String statistiques = '/api/transactions/statistiques/resume';
  
  // Timeout réduit pour plus de réactivité
  static const Duration timeout = Duration(seconds: 15);
}



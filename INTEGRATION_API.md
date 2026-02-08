# Guide d'Intégration API - Application Gestion Financier

## ✅ Intégration Complétée

L'application Flutter est maintenant complètement intégrée avec le backend Node.js via l'API REST.

## 🔧 Configuration Backend

### Démarrage du Serveur
```bash
cd gestion_financier_backend
node server.js
```

Le serveur doit être en cours d'exécution sur `http://localhost:5000`

### Base de Données
- MongoDB Atlas configuré
- 16 catégories par défaut créées automatiquement au démarrage
- Modèles : Utilisateur, Transaction, Catégorie, Budget, Carte, ObjectifEpargne, Notification

## 📱 Configuration Flutter

### Dépendances Installées
- `http ^1.2.0` - Requêtes HTTP
- `shared_preferences ^2.2.2` - Stockage local du token JWT
- `provider ^6.1.1` - Gestion d'état

### Structure des Providers

1. **AuthProvider** (`lib/providers/auth_provider.dart`)
   - Gère l'authentification (inscription, connexion, déconnexion)
   - Stocke et vérifie le token JWT
   - Maintient l'état de connexion

2. **DashboardProvider** (`lib/providers/dashboard_provider.dart`)
   - Charge les statistiques financières
   - Récupère les transactions récentes
   - Gère les données utilisateur

3. **TransactionProvider** (`lib/providers/transaction_provider.dart`)
   - CRUD complet des transactions
   - Filtrage par type et catégorie
   - Gestion des catégories

4. **NotificationProvider** (`lib/providers/notification_provider.dart`)
   - Récupération des notifications
   - Marquer comme lue
   - Comptage des notifications non lues

5. **CarteProvider** (`lib/providers/carte_provider.dart`)
   - Gestion des cartes/comptes bancaires
   - Calcul du solde total
   - CRUD complet

## 🎯 Fonctionnalités Intégrées

### ✅ Pages Mises à Jour

#### Pages d'Authentification
- **Connexion** (`lib/pages/auth/connexion_page.dart`)
  - Validation email/mot de passe
  - Affichage des erreurs en temps réel
  - Indicateur de chargement
  - Navigation automatique vers le dashboard

- **Inscription** (`lib/pages/auth/inscription_page.dart`)
  - Création de compte utilisateur
  - Validation des champs
  - Gestion des erreurs API
  - Navigation vers la page de succès

#### Dashboard
- **Page Principale** (`lib/pages/dashboard/dashboard_page.dart`)
  - Affichage du nom de l'utilisateur connecté
  - Solde total calculé (revenus - dépenses)
  - Revenus et dépenses totaux
  - Liste des 3 dernières transactions
  - Conversion des emojis de catégories en icônes Flutter
  - Gestion du chargement et des erreurs

#### Transactions
- **Ajouter une Dépense** (`lib/pages/transactions/add_expense_page.dart`)
  - Sélection de catégorie depuis l'API
  - Création de transaction via API
  - Validation du montant
  - Rafraîchissement automatique du dashboard

### 🔐 Gestion de Session

#### Vérification au Démarrage
- Splash screen personnalisé (`lib/main.dart`)
- Vérification automatique du token JWT
- Navigation conditionnelle :
  - Token valide → Dashboard
  - Pas de token → Onboarding

#### Persistance de Session
- Token JWT stocké dans SharedPreferences
- Expiration : 30 jours
- Déconnexion automatique si token invalide

## 📡 API Service (`lib/services/api_service.dart`)

### Configuration
```dart
baseUrl: 'http://localhost:5000/api'
timeout: 30 secondes
```

### Endpoints Disponibles

#### Authentification
- `POST /auth/inscription` - Créer un compte
- `POST /auth/connexion` - Se connecter
- `GET /auth/profil` - Obtenir le profil
- `POST /auth/deconnexion` - Se déconnecter

#### Transactions
- `GET /transactions` - Liste avec filtres
- `POST /transactions` - Créer
- `PUT /transactions/:id` - Modifier
- `DELETE /transactions/:id` - Supprimer
- `GET /transactions/statistiques` - Statistiques

#### Catégories
- `GET /categories` - Toutes les catégories

#### Cartes
- `GET /cartes` - Liste
- `POST /cartes` - Créer
- `DELETE /cartes/:id` - Supprimer

#### Notifications
- `GET /notifications` - Liste
- `PUT /notifications/:id/lire` - Marquer comme lue

## 🚀 Démarrage de l'Application

### 1. Démarrer le Backend
```bash
cd gestion_financier_backend
node server.js
```

Vous devriez voir :
```
✅ Serveur en cours d'exécution sur le port 5000
✅ Connecté à MongoDB Atlas
✅ 16 catégories par défaut créées
```

### 2. Lancer l'Application Flutter
```bash
cd gestion_financier_mobile
flutter run
```

### 3. Tester le Flux Complet

#### Premier Lancement
1. L'application affiche le splash screen
2. Pas de token → Onboarding s'affiche
3. Naviguer vers "Se connecter" ou "S'inscrire"

#### Inscription
1. Remplir le formulaire (nom, email, mot de passe)
2. Cliquer sur "S'inscrire"
3. → L'API crée l'utilisateur
4. → Token JWT sauvegardé
5. → Navigation vers la page de succès

#### Connexion
1. Entrer email et mot de passe
2. Cliquer sur "Se connecter"
3. → L'API vérifie les identifiants
4. → Token JWT sauvegardé
5. → Navigation vers le Dashboard

#### Dashboard
1. Affichage du nom utilisateur
2. Chargement des statistiques
3. Affichage solde/revenus/dépenses
4. Liste des transactions récentes

#### Ajouter une Transaction
1. Cliquer sur le bouton "+"
2. Entrer le montant
3. Sélectionner une catégorie (chargée depuis l'API)
4. Ajouter une description (optionnelle)
5. Cliquer sur "Confirmer"
6. → Transaction créée dans MongoDB
7. → Dashboard rafraîchi automatiquement

## 🔄 Gestion d'État avec Provider

### Pattern Utilisé
```dart
// Dans une page
Consumer<DashboardProvider>(
  builder: (context, provider, child) {
    if (provider.chargement) {
      return CircularProgressIndicator();
    }
    return Text('Solde: ${provider.soldeTotal}');
  },
)
```

### Avantages
- Séparation de la logique métier et de l'UI
- Rechargement automatique des widgets
- Gestion centralisée des erreurs
- Code plus maintenable

## 📝 Compte de Test

Si vous avez créé le compte test dans Postman :
```
Email: jean.mbarga@test.com
Mot de passe: password123
```

## 🐛 Résolution de Problèmes

### Le serveur ne démarre pas
- Vérifier que MongoDB Atlas est accessible
- Vérifier la connexion internet
- Vérifier le fichier `.env` (si utilisé)

### L'application ne se connecte pas
- Vérifier que le backend est en cours d'exécution
- Vérifier l'URL de l'API dans `api_config.dart`
- Pour Android : utiliser `10.0.2.2:5000` au lieu de `localhost:5000`
- Pour iOS : `localhost:5000` fonctionne

### Erreur "Token invalide"
- Le token a expiré (30 jours)
- Se déconnecter et se reconnecter

### Les données ne s'affichent pas
- Vérifier les logs du serveur backend
- Vérifier la console Flutter pour les erreurs
- Utiliser les outils de débogage réseau

## 📚 Prochaines Étapes Suggérées

### Fonctionnalités à Ajouter
1. **Budgets** - Intégration complète avec l'API
2. **Objectifs d'Épargne** - CRUD complet
3. **Statistiques Détaillées** - Graphiques avec données réelles
4. **Notifications Push** - Alertes en temps réel
5. **Mode Offline** - Cache local avec synchronisation
6. **Recherche de Transactions** - Filtres avancés
7. **Export PDF/Excel** - Rapports financiers
8. **Multi-devises** - Support de plusieurs monnaies

### Améliorations Techniques
1. **Pagination** - Pour les listes longues
2. **Pull to Refresh** - Rafraîchissement manuel
3. **Optimisation des Images** - Compression et cache
4. **Tests Unitaires** - Couverture des providers
5. **Tests d'Intégration** - Scénarios complets
6. **CI/CD** - Déploiement automatique

## ✨ Résumé

L'application est maintenant **entièrement fonctionnelle** avec :
- ✅ Authentification complète (JWT)
- ✅ Dashboard avec données réelles
- ✅ Création de transactions
- ✅ Gestion de session persistante
- ✅ Providers pour toutes les ressources
- ✅ Gestion d'erreurs robuste
- ✅ UI responsive et animations

Vous pouvez maintenant créer un compte, vous connecter, voir vos statistiques et ajouter des transactions !

## 🎓 Commandes Utiles

```bash
# Backend
cd gestion_financier_backend
npm install                  # Installer les dépendances
node server.js              # Démarrer le serveur
npm run dev                 # Mode développement (si nodemon configuré)

# Flutter
cd gestion_financier_mobile
flutter pub get             # Installer les dépendances
flutter run                 # Lancer l'app
flutter clean               # Nettoyer le cache
flutter pub upgrade         # Mettre à jour les packages
```

---
**Date de Mise à Jour:** 5 février 2026
**Version:** 1.0.0

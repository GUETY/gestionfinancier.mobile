// ============================================================
// FICHIER PRINCIPAL DU SERVEUR — server.js
// Application : Gestion Financière
// ============================================================

// --- Importation des modules nécessaires ---
const express = require('express');        // Framework web Node.js
const mongoose = require('mongoose');      // ODM pour MongoDB
const cors = require('cors');              // Middleware pour autoriser les requêtes cross-origin (Flutter, Web...)
const path = require('path');             // Module Node.js pour gérer les chemins de fichiers
const dotenv = require('dotenv');         // Module pour charger les variables d'environnement depuis .env
const { Categorie } = require('./models');// Import du modèle Categorie pour créer les catégories par défaut
const { gestionnaireErreur, routeNonTrouvee } = require('./middleware/erreur'); // Middlewares de gestion des erreurs

// --- Chargement des variables d'environnement ---
// Sur Render, les variables sont injectées directement dans process.env
// Le fichier .env est utilisé uniquement en local
// Si le fichier .env n'existe pas (cas Render), dotenv l'ignore silencieusement
dotenv.config({ path: path.join(__dirname, '.env') });

// --- Initialisation de l'application Express ---
const app = express();

// --- Configuration CORS ---
// CORS = Cross-Origin Resource Sharing
// Permet à Flutter Web et Flutter Mobile d'appeler l'API depuis n'importe quelle origine
const corsOptions = {
  origin: true,                                              // Accepter toutes les origines (développement + production)
  credentials: true,                                         // Autoriser l'envoi de cookies et headers d'authentification
  methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],     // Méthodes HTTP autorisées
  allowedHeaders: ['Content-Type', 'Authorization'],        // Headers autorisés dans les requêtes
};

// --- Application des middlewares globaux ---
app.use(cors(corsOptions));                                  // Appliquer la config CORS à toutes les routes
app.use(express.json({ limit: '10mb' }));                   // Parser le JSON — limite à 10mb pour les images en base64
app.use(express.urlencoded({ extended: true, limit: '10mb' })); // Parser les données de formulaires URL-encoded

// --- Middleware de logging des requêtes ---
// Affiche dans les logs chaque requête reçue (utile pour le débogage)
app.use((req, res, next) => {
  console.log(`\n📨 ${req.method} ${req.url}`);             // Méthode HTTP + URL appelée
  console.log('Headers:', JSON.stringify(req.headers, null, 2)); // Headers de la requête
  if (req.body && Object.keys(req.body).length > 0) {       // Si la requête contient un body
    console.log('Body:', JSON.stringify(req.body, null, 2)); // Afficher le body
  }
  next();                                                    // Passer au middleware suivant
});


// --- Route de ping pour réveil Render ---
// GET /ping → { status: "awake", timestamp: ... }
app.get('/ping', (req, res) => {
  res.json({
    status: 'awake',
    timestamp: new Date().toISOString()
  });
});

// --- Route de test (racine de l'API) ---
// Permet de vérifier que le serveur fonctionne en visitant l'URL principale
app.get('/', (req, res) => {
  res.json({ 
    message: 'API Gestion Financière - Bienvenue !', // Message de bienvenue
    version: '1.0.0',                                // Version de l'API
    status: 'active'                                 // Statut du serveur
  });
});

// --- Route de réinitialisation du mot de passe via lien web ---
// Cette route est appelée quand l'utilisateur clique sur le lien reçu par email
// Elle redirige automatiquement vers l'application mobile via un deep link
app.get('/reset-password/:token', (req, res) => {
  const { token } = req.params; // Récupérer le token depuis l'URL

  // Renvoyer une page HTML qui redirige vers le deep link mobile
  res.send(`
    <html lang="fr">
      <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Redirection vers l'application</title>
        <script>
          // Rediriger automatiquement vers le deep link mobile au chargement
          window.onload = function() {
            window.location.href = 'gestionfinancier://reset-password/${token}';
            // Si la redirection échoue après 2 secondes, afficher le lien manuel
            setTimeout(function() {
              document.getElementById('manual-link').style.display = 'block';
            }, 2000);
          }
        </script>
        <style>
          body { font-family: Arial, sans-serif; background: #101622; color: #fff; text-align: center; padding: 40px; }
          .container { background: #181e2c; border-radius: 12px; padding: 32px; max-width: 400px; margin: 40px auto; box-shadow: 0 8px 32px #0003; }
          .token { color: #0d59f2; word-break: break-all; }
          a { color: #0d59f2; text-decoration: underline; }
        </style>
      </head>
      <body>
        <div class="container">
          <h2>Redirection vers l'application mobile…</h2>
          <p>Si rien ne se passe, cliquez sur le lien ci-dessous ou copiez-le dans l'application mobile :</p>
          <div id="manual-link" style="display:none; margin-top:24px;">
            <a href="gestionfinancier://reset-password/${token}">
              gestionfinancier://reset-password/<span class="token">${token}</span>
            </a>
          </div>
          <hr style="margin:32px 0; border:0; border-top:1px solid #222;">
          <p style="font-size:13px; color:#90a4cb;">Sécurité renforcée — Gestion Financière</p>
        </div>
      </body>
    </html>
  `);
});

// --- Déclaration de toutes les routes de l'API ---
app.use('/api/auth', require('./routes/authRoutes'));                    // Routes authentification (login, register...)
app.use('/api/auth', require('./routes/googleAuth'));                    // Routes authentification Google OAuth
app.use('/api/utilisateurs', require('./routes/utilisateurRoutes'));     // Routes gestion des utilisateurs
app.use('/api/transactions', require('./routes/transactionRoutes'));     // Routes gestion des transactions financières
app.use('/api/budgets', require('./routes/budgetRoutes'));               // Routes gestion des budgets
app.use('/api/cartes', require('./routes/carteRoutes'));                 // Routes gestion des cartes bancaires
app.use('/api/objectifs', require('./routes/objectifEpargneRoutes'));    // Routes gestion des objectifs d'épargne
app.use('/api/categories', require('./routes/categorieRoutes'));         // Routes gestion des catégories
app.use('/api/notifications', require('./routes/notificationRoutes'));   // Routes gestion des notifications
app.use('/api/support', require('./routes/supportRoutes'));              // Routes support utilisateur

// --- Middlewares de gestion des erreurs ---
// IMPORTANT : Ces middlewares doivent toujours être APRÈS toutes les routes
app.use(routeNonTrouvee);    // Intercepte les routes inexistantes → retourne une erreur 404
app.use(gestionnaireErreur); // Intercepte toutes les autres erreurs → retourne une réponse d'erreur formatée

// --- Configuration du port ---
// Sur Render : process.env.PORT est fourni automatiquement par la plateforme
// En local   : utilise le port 5000 défini dans le fichier .env
const PORT = process.env.PORT || 5000;

// --- Fonction de connexion à MongoDB et démarrage du serveur ---
const connectDB = async () => {
  try {
    // Tentative de connexion à MongoDB
    // Sur Render  : utilise MONGODB_URI défini dans les variables d'environnement Render
    // En local    : utilise MONGODB_URI du fichier .env
    // Par défaut  : se connecte à MongoDB local si aucune variable n'est définie
    await mongoose.connect(process.env.MONGODB_URI || 'mongodb://localhost:27017/gestion_financier');
    
    console.log('✅ MongoDB connecté avec succès'); // Confirmation de la connexion

    // Créer automatiquement les catégories par défaut si elles n'existent pas encore
    await Categorie.creerCategoriesParDefaut();

    // Démarrer le serveur Express après la connexion réussie à MongoDB
    // '0.0.0.0' = écouter sur toutes les interfaces réseau (obligatoire pour Render)
    app.listen(PORT, '0.0.0.0', () => {
      console.log(`🚀 Serveur démarré sur le port ${PORT}`);

      // ✅ CORRECTION : Afficher l'URL de production depuis les variables d'environnement
      // En local  → affiche http://localhost:5000
      // Sur Render → affiche https://gestion-financier-backend.onrender.com
      const baseUrl = process.env.BASE_URL || `http://localhost:${PORT}`;
      console.log(`📡 API disponible sur ${baseUrl}`);
      console.log(`🌍 Environnement : ${process.env.NODE_ENV || 'development'}`);
    });

  } catch (error) {
    // En cas d'échec de connexion MongoDB, afficher l'erreur et arrêter le serveur
    console.error('❌ Erreur de connexion à MongoDB:', error.message);
    process.exit(1); // Code 1 = arrêt avec erreur
  }
};

// --- Lancement de la connexion et du serveur ---
connectDB();

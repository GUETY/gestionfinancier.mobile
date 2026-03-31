const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');
const path = require('path');
const dotenv = require('dotenv');
const { Categorie } = require('./models');
const { gestionnaireErreur, routeNonTrouvee } = require('./middleware/erreur');

// Charger les variables d'environnement (toujours depuis le dossier backend)
dotenv.config({ path: path.join(__dirname, '.env') });

const app = express();

// Configuration CORS pour Flutter Web
const corsOptions = {
  origin: true, // Accepter toutes les origines en développement
  credentials: true,
  methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization'],
};

// Middlewares
app.use(cors(corsOptions)); // Permettre les requêtes depuis Flutter Web
app.use(express.json({ limit: '10mb' })); // Parser le JSON avec limite augmentée pour les images
app.use(express.urlencoded({ extended: true, limit: '10mb' })); // Parser les données URL-encoded

// Logger toutes les requêtes
app.use((req, res, next) => {
  console.log(`\n📨 ${req.method} ${req.url}`);
  console.log('Headers:', JSON.stringify(req.headers, null, 2));
  if (req.body && Object.keys(req.body).length > 0) {
    console.log('Body:', JSON.stringify(req.body, null, 2));
  }
  next();
});

// Route de test
app.get('/', (req, res) => {
  res.json({ 
    message: 'API Gestion Financière - Bienvenue !',
    version: '1.0.0',
    status: 'active'
  });
});


// Route pour la réinitialisation du mot de passe via lien web
app.get('/reset-password/:token', (req, res) => {
  const { token } = req.params;
  res.send(`
    <html lang="fr">
      <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Redirection vers l’application</title>
        <script>
          // Redirige automatiquement vers le deep link mobile
          window.onload = function() {
            window.location.href = 'gestionfinancier://reset-password/${token}';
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
          <h2>Redirection vers l’application mobile…</h2>
          <p>Si rien ne se passe, cliquez sur le lien ci-dessous ou copiez-le dans l’application mobile :</p>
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

// Routes de l'API
app.use('/api/auth', require('./routes/authRoutes'));
app.use('/api/auth', require('./routes/googleAuth'));
app.use('/api/utilisateurs', require('./routes/utilisateurRoutes'));
app.use('/api/transactions', require('./routes/transactionRoutes'));
app.use('/api/budgets', require('./routes/budgetRoutes'));
app.use('/api/cartes', require('./routes/carteRoutes'));
app.use('/api/objectifs', require('./routes/objectifEpargneRoutes'));
app.use('/api/categories', require('./routes/categorieRoutes'));
app.use('/api/notifications', require('./routes/notificationRoutes'));
app.use('/api/support', require('./routes/supportRoutes'));

// Middleware de gestion des erreurs (doit être après les routes)
app.use(routeNonTrouvee);
app.use(gestionnaireErreur);

// Port du serveur
const PORT = process.env.PORT || 5000;

// Connexion à MongoDB et démarrage du serveur
const connectDB = async () => {
  try {
    await mongoose.connect(process.env.MONGODB_URI || 'mongodb://localhost:27017/gestion_financier');
    console.log('✅ MongoDB connecté avec succès');
    
    // Créer les catégories par défaut au démarrage
    await Categorie.creerCategoriesParDefaut();
    
    app.listen(PORT, '0.0.0.0', () => {
      console.log(`🚀 Serveur démarré sur le port ${PORT}`);
      console.log(`📡 API disponible sur http://localhost:${PORT}`);
      console.log(`📱 API accessible depuis mobile sur http://192.168.1.75:${PORT}`);
    });
  } catch (error) {
    console.error('❌ Erreur de connexion à MongoDB:', error.message);
    process.exit(1);
  }
};

connectDB();

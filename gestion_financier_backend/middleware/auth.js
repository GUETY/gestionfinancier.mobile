const jwt = require('jsonwebtoken');
const { Utilisateur } = require('../models');

/**
 * Middleware d'authentification JWT
 * Vérifie le token et attache l'utilisateur à la requête
 */
const proteger = async (req, res, next) => {
  console.log('🔐 Middleware proteger appelé');
  try {
    let token;
    
    // Vérifier si le token existe dans les headers
    if (req.headers.authorization && req.headers.authorization.startsWith('Bearer')) {
      token = req.headers.authorization.split(' ')[1];
      console.log('✅ Token trouvé');
    }
    
    // Vérifier si le token existe
    if (!token) {
      return res.status(401).json({
        succes: false,
        message: 'Non autorisé - Token manquant'
      });
    }
    
    try {
      // Vérifier et décoder le token
      const decoded = jwt.verify(token, process.env.JWT_SECRET);
      
      // Récupérer l'utilisateur depuis la base de données
      req.utilisateur = await Utilisateur.findById(decoded.id).select('-motDePasse');
      
      if (!req.utilisateur) {
        return res.status(401).json({
          succes: false,
          message: 'Utilisateur non trouvé'
        });
      }
      
      // Vérifier si le compte est actif
      if (req.utilisateur.statut !== 'actif') {
        return res.status(403).json({
          succes: false,
          message: 'Compte inactif ou suspendu'
        });
      }
      
      console.log('✅ Authentification réussie, appel de next()');
      next();
    } catch (error) {
      console.log('❌ Erreur validation token:', error.message);
      return res.status(401).json({
        succes: false,
        message: 'Token invalide ou expiré'
      });
    }
  } catch (error) {
    console.log('❌ Erreur dans proteger:', error.message);
    res.status(500).json({
      succes: false,
      message: 'Erreur d\'authentification',
      erreur: error.message
    });
  }
};

/**
 * Middleware pour vérifier le statut premium
 */
const verifierPremium = (req, res, next) => {
  if (!req.utilisateur.abonnementPremium.actif) {
    return res.status(403).json({
      succes: false,
      message: 'Cette fonctionnalité nécessite un abonnement Premium'
    });
  }
  
  // Vérifier si l'abonnement n'est pas expiré
  if (req.utilisateur.abonnementPremium.dateFin < new Date()) {
    return res.status(403).json({
      succes: false,
      message: 'Votre abonnement Premium a expiré'
    });
  }
  
  next();
};

module.exports = { proteger, verifierPremium };

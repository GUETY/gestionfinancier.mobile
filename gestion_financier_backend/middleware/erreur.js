/**
 * Middleware de gestion des erreurs
 * Capture toutes les erreurs et renvoie une réponse formatée
 */
const gestionnaireErreur = (err, req, res, next) => {
  console.error('❌ Erreur:', err);
  
  // Erreur de validation Mongoose
  if (err.name === 'ValidationError') {
    const messages = Object.values(err.errors).map(e => e.message);
    return res.status(400).json({
      succes: false,
      message: 'Erreur de validation',
      erreurs: messages
    });
  }
  
  // Erreur de duplication MongoDB (ex: email déjà utilisé)
  if (err.code === 11000) {
    const champ = Object.keys(err.keyPattern)[0];
    return res.status(400).json({
      succes: false,
      message: `Le champ ${champ} existe déjà`
    });
  }
  
  // Erreur de cast MongoDB (ID invalide)
  if (err.name === 'CastError') {
    return res.status(400).json({
      succes: false,
      message: 'ID invalide'
    });
  }
  
  // Erreur JWT
  if (err.name === 'JsonWebTokenError') {
    return res.status(401).json({
      succes: false,
      message: 'Token invalide'
    });
  }
  
  if (err.name === 'TokenExpiredError') {
    return res.status(401).json({
      succes: false,
      message: 'Token expiré'
    });
  }
  
  // Erreur par défaut
  res.status(err.statusCode || 500).json({
    succes: false,
    message: err.message || 'Erreur serveur',
    ...(process.env.NODE_ENV === 'development' && { stack: err.stack })
  });
};

/**
 * Middleware pour les routes non trouvées
 */
const routeNonTrouvee = (req, res, next) => {
  res.status(404).json({
    succes: false,
    message: `Route non trouvée - ${req.originalUrl}`
  });
};

module.exports = { gestionnaireErreur, routeNonTrouvee };

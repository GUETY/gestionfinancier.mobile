/**
 * Point d'entrée pour tous les modèles
 * Facilite l'importation des modèles dans d'autres fichiers
 */

const Utilisateur = require('./Utilisateur');
const Transaction = require('./Transaction');
const Categorie = require('./Categorie');
const Budget = require('./Budget');
const Carte = require('./Carte');
const ObjectifEpargne = require('./ObjectifEpargne');
const Notification = require('./Notification');

module.exports = {
  Utilisateur,
  Transaction,
  Categorie,
  Budget,
  Carte,
  ObjectifEpargne,
  Notification
};

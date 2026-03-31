const mongoose = require('mongoose');

/**
 * Schéma pour le modèle Notification
 * Gère toutes les notifications de l'application
 */
const notificationSchema = new mongoose.Schema({
  // Référence à l'utilisateur
  utilisateur: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Utilisateur',
    required: [true, 'L\'utilisateur est requis']
  },
  
  // Type de notification
  type: {
    type: String,
    enum: [
      'transaction',          // Nouvelle transaction
      'budget_alerte',        // Alerte de budget
      'budget_depasse',       // Budget dépassé
      'objectif_atteint',     // Objectif d'épargne atteint
      'objectif_progres',     // Progrès sur un objectif
      'carte_expiration',     // Carte bientôt expirée
      'carte_solde_faible',   // Solde de carte faible
      'epargne_automatique',  // Prélèvement d'épargne automatique
      'rappel_paiement',      // Rappel de paiement à venir
      'securite',            // Notification de sécurité
      'systeme',             // Notification système
      'promotion',           // Promotion ou offre
      'autre'
    ],
    required: [true, 'Le type de notification est requis']
  },
  
  // Contenu de la notification
  titre: {
    type: String,
    required: [true, 'Le titre est requis'],
    trim: true
  },
  message: {
    type: String,
    required: [true, 'Le message est requis'],
    trim: true
  },
  
  // Icône et couleur
  icone: {
    type: String,
    default: '🔔'
  },
  couleur: {
    type: String,
    default: '#6C63FF'
  },
  
  // Statut de lecture
  lue: {
    type: Boolean,
    default: false
  },
  dateLecture: {
    type: Date
  },
  
  // Action liée à la notification
  action: {
    type: {
      type: String,
      enum: ['navigation', 'externe', 'aucune'],
      default: 'aucune'
    },
    destination: String, // Route ou URL de destination
    donnees: mongoose.Schema.Types.Mixed // Données supplémentaires pour l'action
  },
  
  // Références à d'autres entités
  reference: {
    type: {
      type: String,
      enum: ['transaction', 'budget', 'objectif', 'carte', 'autre', 'aucune'],
      default: 'aucune'
    },
    id: mongoose.Schema.Types.ObjectId // ID de l'entité référencée
  },
  
  // Priorité
  priorite: {
    type: String,
    enum: ['basse', 'normale', 'haute', 'urgente'],
    default: 'normale'
  },
  
  // Canaux de notification
  canaux: {
    app: {
      type: Boolean,
      default: true
    },
    email: {
      type: Boolean,
      default: false
    },
    push: {
      type: Boolean,
      default: true
    }
  },
  
  // État d'envoi
  envoye: {
    app: {
      type: Boolean,
      default: false
    },
    email: {
      type: Boolean,
      default: false
    },
    push: {
      type: Boolean,
      default: false
    }
  },
  dateEnvoi: {
    type: Date
  },
  
  // Expiration
  expire: {
    type: Boolean,
    default: false
  },
  dateExpiration: {
    type: Date
  },
  
  // Planification
  planifiee: {
    type: Boolean,
    default: false
  },
  datePlanification: {
    type: Date
  },
  
  // Métadonnées
  metadonnees: mongoose.Schema.Types.Mixed
  
}, {
  timestamps: true
});

/**
 * Index pour améliorer les performances
 */
notificationSchema.index({ utilisateur: 1, lue: 1, createdAt: -1 });
notificationSchema.index({ utilisateur: 1, type: 1 });
notificationSchema.index({ utilisateur: 1, priorite: 1 });
notificationSchema.index({ dateExpiration: 1 }, { expireAfterSeconds: 0 }); // TTL index pour auto-suppression

/**
 * Méthode pour marquer la notification comme lue
 */
notificationSchema.methods.marquerCommeLue = function() {
  this.lue = true;
  this.dateLecture = new Date();
  return this.save();
};

/**
 * Méthode statique pour marquer toutes les notifications d'un utilisateur comme lues
 */
notificationSchema.statics.marquerToutesCommeLues = async function(utilisateurId) {
  return await this.updateMany(
    { utilisateur: utilisateurId, lue: false },
    { lue: true, dateLecture: new Date() }
  );
};

/**
 * Méthode statique pour compter les notifications non lues
 */
notificationSchema.statics.compterNonLues = async function(utilisateurId) {
  return await this.countDocuments({ utilisateur: utilisateurId, lue: false });
};

/**
 * Méthode statique pour créer une notification d'alerte de budget
 */
notificationSchema.statics.creerAlerteBudget = async function(utilisateurId, budget, pourcentage) {
  return await this.create({
    utilisateur: utilisateurId,
    type: 'budget_alerte',
    titre: `⚠️ Alerte Budget: ${budget.nom}`,
    message: `Vous avez utilisé ${pourcentage.toFixed(0)}% de votre budget "${budget.nom}".`,
    icone: '⚠️',
    couleur: '#FF9800',
    priorite: 'haute',
    reference: {
      type: 'budget',
      id: budget._id
    },
    action: {
      type: 'navigation',
      destination: '/budgets',
      donnees: { budgetId: budget._id }
    }
  });
};

/**
 * Méthode statique pour créer une notification d'objectif atteint
 */
notificationSchema.statics.creerObjectifAtteint = async function(utilisateurId, objectif) {
  console.log('[Notification] Création notification objectif atteint', {
    utilisateur: utilisateurId,
    objectifId: objectif._id,
    nom: objectif.nom
  });
  return await this.create({
    utilisateur: utilisateurId,
    type: 'objectif_atteint',
    titre: `🎉 Objectif Atteint: ${objectif.nom}`,
    message: `Félicitations ! Vous avez atteint votre objectif d'épargne "${objectif.nom}".`,
    icone: '🎉',
    couleur: '#4CAF50',
    priorite: 'haute',
    reference: {
      type: 'objectif',
      id: objectif._id
    },
    action: {
      type: 'navigation',
      destination: '/objectifs',
      donnees: { objectifId: objectif._id }
    }
  });
};

/**
 * Méthode statique pour créer une notification liée à une transaction
 */
notificationSchema.statics.creerNotificationTransaction = async function(utilisateurId, transaction) {
  const estDepense = transaction.type === 'depense';
  const signe = estDepense ? '-' : '+';
  const devise = transaction.devise || 'XAF';
  const nomCategorie = transaction.categorie?.nom || 'Categorie';

  return await this.create({
    utilisateur: utilisateurId,
    type: 'transaction',
    titre: estDepense ? 'Nouvelle depense ajoutee' : 'Nouveau revenu ajoute',
    message: `${signe}${transaction.montant} ${devise} - ${nomCategorie}`,
    icone: transaction.categorie?.icone || (estDepense ? 'shopping_bag' : 'account_balance_wallet'),
    couleur: transaction.categorie?.couleur || (estDepense ? '#F43F5E' : '#22C55E'),
    priorite: 'normale',
    reference: {
      type: 'transaction',
      id: transaction._id
    },
    action: {
      type: 'navigation',
      destination: '/transactions',
      donnees: { transactionId: transaction._id }
    }
  });
};

/**
 * Hook pré-sauvegarde : Définir la date d'envoi si la notification est envoyée
 */
notificationSchema.pre('save', function(next) {
  if (typeof next === 'function') {
    if (this.envoye && (this.envoye.app || this.envoye.email || this.envoye.push)) {
      if (!this.dateEnvoi) {
        this.dateEnvoi = new Date();
      }
    }
    next();
  }
});

module.exports = mongoose.model('Notification', notificationSchema);

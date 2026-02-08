const mongoose = require('mongoose');

/**
 * Schéma pour le modèle Budget
 * Gère les budgets mensuels par catégorie
 */
const budgetSchema = new mongoose.Schema({
  // Référence à l'utilisateur
  utilisateur: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Utilisateur',
    required: [true, 'L\'utilisateur est requis']
  },
  
  // Informations du budget
  nom: {
    type: String,
    required: [true, 'Le nom du budget est requis'],
    trim: true
  },
  description: {
    type: String,
    trim: true
  },
  
  // Catégorie associée
  categorie: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Categorie',
    required: [true, 'La catégorie est requise']
  },
  
  // Montant et période
  montantPrevu: {
    type: Number,
    required: [true, 'Le montant prévu est requis'],
    min: [0, 'Le montant doit être positif']
  },
  montantDepense: {
    type: Number,
    default: 0,
    min: [0, 'Le montant dépensé ne peut être négatif']
  },
  devise: {
    type: String,
    default: 'XAF',
    enum: ['XAF', 'EUR', 'USD', 'GBP']
  },
  
  // Période du budget
  periode: {
    type: String,
    enum: ['hebdomadaire', 'mensuel', 'trimestriel', 'annuel', 'personnalise'],
    default: 'mensuel'
  },
  dateDebut: {
    type: Date,
    required: [true, 'La date de début est requise']
  },
  dateFin: {
    type: Date,
    required: [true, 'La date de fin est requise']
  },
  
  // Alertes
  alertes: {
    actives: {
      type: Boolean,
      default: true
    },
    seuils: [{
      pourcentage: {
        type: Number, // Ex: 50, 75, 90, 100
        min: 0,
        max: 100
      },
      notifie: {
        type: Boolean,
        default: false
      },
      dateNotification: Date
    }]
  },
  
  // Récurrence
  recurrent: {
    type: Boolean,
    default: false
  },
  prochainRenouvellement: Date,
  
  // Statut
  actif: {
    type: Boolean,
    default: true
  },
  statut: {
    type: String,
    enum: ['en_cours', 'depasse', 'atteint', 'termine'],
    default: 'en_cours'
  },
  
  // Icône et couleur personnalisées
  icone: String,
  couleur: String
  
}, {
  timestamps: true
});

/**
 * Index pour améliorer les performances
 */
budgetSchema.index({ utilisateur: 1, dateDebut: -1 });
budgetSchema.index({ utilisateur: 1, categorie: 1 });
budgetSchema.index({ utilisateur: 1, statut: 1 });

/**
 * Méthode virtuelle pour calculer le pourcentage utilisé
 */
budgetSchema.virtual('pourcentageUtilise').get(function() {
  if (this.montantPrevu === 0) return 0;
  return (this.montantDepense / this.montantPrevu) * 100;
});

/**
 * Méthode virtuelle pour calculer le montant restant
 */
budgetSchema.virtual('montantRestant').get(function() {
  return Math.max(0, this.montantPrevu - this.montantDepense);
});

/**
 * Méthode pour vérifier si le budget est dépassé
 */
budgetSchema.methods.estDepasse = function() {
  return this.montantDepense > this.montantPrevu;
};

/**
 * Méthode pour mettre à jour le statut du budget
 */
budgetSchema.methods.mettreAJourStatut = function() {
  const pourcentage = this.pourcentageUtilise;
  const maintenant = new Date();
  
  if (maintenant > this.dateFin) {
    this.statut = 'termine';
  } else if (pourcentage >= 100) {
    this.statut = 'depasse';
  } else if (pourcentage === 100) {
    this.statut = 'atteint';
  } else {
    this.statut = 'en_cours';
  }
  
  return this.statut;
};

/**
 * Méthode pour vérifier les seuils d'alerte
 * @returns {Array} - Seuils dépassés qui nécessitent une notification
 */
budgetSchema.methods.verifierAlertes = function() {
  if (!this.alertes.actives) return [];
  
  const pourcentage = this.pourcentageUtilise;
  const alertesAEnvoyer = [];
  
  this.alertes.seuils.forEach(seuil => {
    if (pourcentage >= seuil.pourcentage && !seuil.notifie) {
      alertesAEnvoyer.push(seuil);
      seuil.notifie = true;
      seuil.dateNotification = new Date();
    }
  });
  
  return alertesAEnvoyer;
};

/**
 * Hook pré-sauvegarde : Valider les dates
 */
budgetSchema.pre('save', function(next) {
  if (this.dateDebut >= this.dateFin) {
    return next(new Error('La date de fin doit être postérieure à la date de début'));
  }
  
  // Mettre à jour le statut automatiquement
  this.mettreAJourStatut();
  
  next();
});

module.exports = mongoose.model('Budget', budgetSchema);

const mongoose = require('mongoose');

/**
 * Schéma pour le modèle ObjectifEpargne
 * Gère les objectifs d'épargne de l'utilisateur
 */
const objectifEpargneSchema = new mongoose.Schema({
  // Référence à l'utilisateur
  utilisateur: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Utilisateur',
    required: [true, 'L\'utilisateur est requis']
  },
  
  // Informations de l'objectif
  nom: {
    type: String,
    required: [true, 'Le nom de l\'objectif est requis'],
    trim: true
  },
  description: {
    type: String,
    trim: true
  },
  
  // Montants
  montantCible: {
    type: Number,
    required: [true, 'Le montant cible est requis'],
    min: [0, 'Le montant cible doit être positif']
  },
  montantActuel: {
    type: Number,
    default: 0,
    min: [0, 'Le montant actuel ne peut être négatif']
  },
  devise: {
    type: String,
    default: 'XAF',
    enum: ['XAF', 'EUR', 'USD', 'GBP']
  },
  
  // Dates
  dateDebut: {
    type: Date,
    default: Date.now,
    required: true
  },
  dateEcheance: {
    type: Date,
    required: [true, 'La date d\'échéance est requise']
  },
  dateAtteint: {
    type: Date // Date à laquelle l'objectif a été atteint
  },
  
  // Épargne automatique
  epargneAutomatique: {
    active: {
      type: Boolean,
      default: false
    },
    montant: {
      type: Number,
      min: 0
    },
    frequence: {
      type: String,
      enum: ['quotidienne', 'hebdomadaire', 'mensuelle'],
      default: 'mensuelle'
    },
    jourDuMois: {
      type: Number, // 1-31
      min: 1,
      max: 31
    },
    jourDeLaSemaine: {
      type: String, // lundi, mardi, etc.
      enum: ['lundi', 'mardi', 'mercredi', 'jeudi', 'vendredi', 'samedi', 'dimanche']
    },
    prochainPrelevement: Date
  },
  
  // Catégorie d'objectif
  categorie: {
    type: String,
    enum: [
      'Voiture',
      'Vacances',
      'Urgence',
      'Maison',
      'Education',
      'Mariage',
      'Retraite',
      'Electronique',
      'Santé',
      'Business',
      'Sport',
      'Autre'
    ],
    default: 'Autre'
  },
  
  // Apparence
  icone: {
    type: String,
    default: '🎯'
  },
  couleur: {
    type: String,
    default: '#6C63FF'
  },
  image: {
    type: String // URL d'une image inspirante
  },
  
  // Priorité
  priorite: {
    type: String,
    enum: ['haute', 'moyenne', 'basse'],
    default: 'moyenne'
  },
  
  // Statut
  statut: {
    type: String,
    enum: ['en_cours', 'atteint', 'abandonne', 'pause'],
    default: 'en_cours'
  },
  actif: {
    type: Boolean,
    default: true
  },
  
  // Historique des contributions
  contributions: [{
    montant: {
      type: Number,
      required: true
    },
    date: {
      type: Date,
      default: Date.now
    },
    type: {
      type: String,
      enum: ['ajout', 'retrait', 'automatique'],
      default: 'ajout'
    },
    note: String
  }],
  
  // Notifications
  notifications: {
    actives: {
      type: Boolean,
      default: true
    },
    rappelContribution: {
      type: Boolean,
      default: false
    },
    frequenceRappel: {
      type: String,
      enum: ['hebdomadaire', 'mensuelle'],
      default: 'mensuelle'
    }
  },
  
  // Notes et motivation
  notes: {
    type: String,
    trim: true
  }
  
}, {
  timestamps: true
});

/**
 * Index pour améliorer les performances
 */
objectifEpargneSchema.index({ utilisateur: 1, statut: 1 });
objectifEpargneSchema.index({ utilisateur: 1, dateEcheance: 1 });

/**
 * Méthode virtuelle pour calculer le pourcentage de progression
 */
objectifEpargneSchema.virtual('pourcentageProgression').get(function() {
  if (this.montantCible === 0) return 0;
  return Math.min(100, (this.montantActuel / this.montantCible) * 100);
});

/**
 * Méthode virtuelle pour calculer le montant restant
 */
objectifEpargneSchema.virtual('montantRestant').get(function() {
  return Math.max(0, this.montantCible - this.montantActuel);
});

/**
 * Méthode virtuelle pour calculer les jours restants
 */
objectifEpargneSchema.virtual('joursRestants').get(function() {
  const maintenant = new Date();
  const diff = this.dateEcheance - maintenant;
  return Math.ceil(diff / (1000 * 60 * 60 * 24));
});

/**
 * Méthode pour calculer l'épargne mensuelle nécessaire
 */
objectifEpargneSchema.methods.epargneNecessaireParMois = function() {
  const montantRestant = this.montantRestant;
  const joursRestants = this.joursRestants;
  
  if (joursRestants <= 0) return montantRestant;
  
  const moisRestants = joursRestants / 30;
  return montantRestant / moisRestants;
};

/**
 * Méthode pour ajouter une contribution
 * @param {Number} montant - Montant de la contribution
 * @param {String} type - Type de contribution
 * @param {String} note - Note optionnelle
 */
objectifEpargneSchema.methods.ajouterContribution = function(montant, type = 'ajout', note = '') {
  this.contributions.push({
    montant,
    type,
    note,
    date: new Date()
  });
  
  if (type === 'ajout' || type === 'automatique') {
    this.montantActuel += montant;
  } else if (type === 'retrait') {
    this.montantActuel = Math.max(0, this.montantActuel - montant);
  }
  
  // Vérifier si l'objectif est atteint
  if (this.montantActuel >= this.montantCible && this.statut === 'en_cours') {
    this.statut = 'atteint';
    this.dateAtteint = new Date();
  }
  
  return this;
};

/**
 * Méthode pour calculer la prochaine date de prélèvement automatique
 */
objectifEpargneSchema.methods.calculerProchainPrelevement = function() {
  if (!this.epargneAutomatique.active) return null;
  
  const maintenant = new Date();
  let prochaineDate = new Date(maintenant);
  
  switch (this.epargneAutomatique.frequence) {
    case 'quotidienne':
      prochaineDate.setDate(prochaineDate.getDate() + 1);
      break;
    case 'hebdomadaire':
      prochaineDate.setDate(prochaineDate.getDate() + 7);
      break;
    case 'mensuelle':
      prochaineDate.setMonth(prochaineDate.getMonth() + 1);
      if (this.epargneAutomatique.jourDuMois) {
        prochaineDate.setDate(this.epargneAutomatique.jourDuMois);
      }
      break;
  }
  
  this.epargneAutomatique.prochainPrelevement = prochaineDate;
  return prochaineDate;
};


/**
 * Hook pré-sauvegarde : Valider les dates (version async/throw)
 */
objectifEpargneSchema.pre('save', async function() {
  if (this.dateDebut >= this.dateEcheance) {
    throw new Error('La date d\'échéance doit être postérieure à la date de début');
  }
  // Calculer le prochain prélèvement si l'épargne automatique est active
  if (this.epargneAutomatique.active && !this.epargneAutomatique.prochainPrelevement) {
    this.calculerProchainPrelevement();
  }
});

module.exports = mongoose.model('ObjectifEpargne', objectifEpargneSchema);

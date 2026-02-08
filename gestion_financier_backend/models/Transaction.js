const mongoose = require('mongoose');

/**
 * Schéma pour le modèle Transaction
 * Gère toutes les transactions financières (dépenses et revenus)
 */
const transactionSchema = new mongoose.Schema({
  // Référence à l'utilisateur
  utilisateur: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Utilisateur',
    required: [true, 'L\'utilisateur est requis']
  },
  
  // Informations de la transaction
  type: {
    type: String,
    enum: ['depense', 'revenu'],
    required: [true, 'Le type de transaction est requis']
  },
  montant: {
    type: Number,
    required: [true, 'Le montant est requis'],
    min: [0, 'Le montant doit être positif']
  },
  devise: {
    type: String,
    default: 'XAF',
    enum: ['XAF', 'EUR', 'USD', 'GBP']
  },
  
  // Catégorisation
  categorie: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Categorie',
    required: [true, 'La catégorie est requise']
  },
  sousCategorie: {
    type: String,
    trim: true
  },
  
  // Description
  titre: {
    type: String,
    required: [true, 'Le titre est requis'],
    trim: true
  },
  description: {
    type: String,
    trim: true
  },
  
  // Date et temps
  date: {
    type: Date,
    required: [true, 'La date est requise'],
    default: Date.now
  },
  
  // Méthode de paiement
  methodePaiement: {
    type: String,
    enum: ['especes', 'carte_bancaire', 'mobile_money', 'virement', 'cheque', 'autre'],
    default: 'especes'
  },
  
  // Carte associée (si paiement par carte)
  carte: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Carte'
  },
  
  // Informations supplémentaires
  recu: {
    type: String, // URL ou chemin du fichier de reçu
    default: null
  },
  localisation: {
    nom: String,
    latitude: Number,
    longitude: Number
  },
  
  // Tags et notes
  tags: [{
    type: String,
    trim: true
  }],
  notes: {
    type: String,
    trim: true
  },
  
  // Transaction récurrente
  recurrente: {
    actif: {
      type: Boolean,
      default: false
    },
    frequence: {
      type: String,
      enum: ['quotidienne', 'hebdomadaire', 'mensuelle', 'annuelle'],
      default: 'mensuelle'
    },
    prochaineDateExecution: Date,
    dateFin: Date
  },
  
  // Statut
  statut: {
    type: String,
    enum: ['en_attente', 'completee', 'annulee'],
    default: 'completee'
  },
  
  // Budget associé
  budget: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Budget'
  }
  
}, {
  timestamps: true // createdAt et updatedAt automatiques
});

/**
 * Index pour améliorer les performances des requêtes
 */
transactionSchema.index({ utilisateur: 1, date: -1 });
transactionSchema.index({ utilisateur: 1, type: 1 });
transactionSchema.index({ utilisateur: 1, categorie: 1 });

/**
 * Méthode virtuelle pour obtenir le mois de la transaction
 */
transactionSchema.virtual('mois').get(function() {
  return this.date.getMonth() + 1;
});

/**
 * Méthode virtuelle pour obtenir l'année de la transaction
 */
transactionSchema.virtual('annee').get(function() {
  return this.date.getFullYear();
});

/**
 * Hook pré-enregistrement : Valider la cohérence des données
 */
transactionSchema.pre('save', async function() {
  // Si paiement par carte, vérifier que la carte est spécifiée
  if (this.methodePaiement === 'carte_bancaire' && !this.carte) {
    throw new Error('Une carte doit être spécifiée pour un paiement par carte bancaire');
  }
});

module.exports = mongoose.model('Transaction', transactionSchema);

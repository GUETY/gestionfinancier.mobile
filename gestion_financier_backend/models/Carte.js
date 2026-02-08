const mongoose = require('mongoose');

/**
 * Schéma pour le modèle Carte
 * Gère les cartes bancaires et comptes de l'utilisateur
 */
const carteSchema = new mongoose.Schema({
  // Référence à l'utilisateur
  utilisateur: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Utilisateur',
    required: [true, 'L\'utilisateur est requis']
  },
  
  // Informations de la carte
  nom: {
    type: String,
    required: [true, 'Le nom de la carte est requis'],
    trim: true
  },
  
  // Type de carte/compte
  type: {
    type: String,
    enum: ['carte_credit', 'carte_debit', 'compte_bancaire', 'mobile_money', 'portefeuille'],
    required: [true, 'Le type est requis']
  },
  
  // Numéro de carte (les 4 derniers chiffres seulement pour la sécurité)
  numeroMasque: {
    type: String, // Format: **** **** **** 1234
    trim: true
  },
  
  // Institution financière
  banque: {
    type: String,
    trim: true
  },
  logoUrl: {
    type: String // URL du logo de la banque
  },
  
  // Solde
  solde: {
    type: Number,
    default: 0
  },
  devise: {
    type: String,
    default: 'XAF',
    enum: ['XAF', 'EUR', 'USD', 'GBP']
  },
  
  // Limite de crédit (pour les cartes de crédit)
  limitCredit: {
    type: Number,
    default: 0
  },
  
  // Dates
  dateExpiration: {
    type: Date
  },
  dateActivation: {
    type: Date,
    default: Date.now
  },
  
  // Apparence personnalisée
  couleur: {
    type: String,
    default: '#6C63FF'
  },
  gradient: {
    debut: String,
    fin: String
  },
  icone: {
    type: String,
    default: '💳'
  },
  
  // Carte principale
  cartePrincipale: {
    type: Boolean,
    default: false
  },
  
  // Carte virtuelle ou physique
  virtuelle: {
    type: Boolean,
    default: false
  },
  
  // Statut
  active: {
    type: Boolean,
    default: true
  },
  statut: {
    type: String,
    enum: ['active', 'bloquee', 'expiree', 'fermee'],
    default: 'active'
  },
  
  // Sécurité
  verrouilleeTemporairement: {
    type: Boolean,
    default: false
  },
  dateVerrouillage: Date,
  
  // Notifications pour cette carte
  notificationsActives: {
    type: Boolean,
    default: true
  },
  alerteLimiteSolde: {
    active: Boolean,
    montant: Number
  },
  
  // Métadonnées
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
carteSchema.index({ utilisateur: 1, active: 1 });
carteSchema.index({ utilisateur: 1, cartePrincipale: 1 });

/**
 * Méthode virtuelle pour calculer le crédit disponible
 */
carteSchema.virtual('creditDisponible').get(function() {
  if (this.type !== 'carte_credit') return 0;
  return Math.max(0, this.limitCredit - Math.abs(this.solde));
});

/**
 * Méthode pour vérifier si la carte est expirée
 */
carteSchema.methods.estExpiree = function() {
  if (!this.dateExpiration) return false;
  return new Date() > this.dateExpiration;
};

/**
 * Méthode pour masquer le numéro de carte
 * @param {String} numeroComplet - Numéro complet de la carte
 * @returns {String} - Numéro masqué
 */
carteSchema.statics.masquerNumero = function(numeroComplet) {
  if (!numeroComplet || numeroComplet.length < 4) return '****';
  const derniers4 = numeroComplet.slice(-4);
  return `**** **** **** ${derniers4}`;
};

/**
 * Méthode pour mettre à jour le solde
 * @param {Number} montant - Montant de la transaction (positif ou négatif)
 */
carteSchema.methods.mettreAJourSolde = function(montant) {
  this.solde += montant;
  
  // Vérifier l'alerte de limite de solde
  if (this.alerteLimiteSolde?.active && this.solde <= this.alerteLimiteSolde.montant) {
    // Déclencher une notification (à implémenter)
    console.log(`⚠️ Alerte: Solde faible sur ${this.nom}`);
  }
  
  return this.solde;
};

/**
 * Hook pré-sauvegarde : Vérifier le statut et la carte principale
 */
carteSchema.pre('save', async function() {
  // Mettre à jour le statut si la carte est expirée
  if (this.estExpiree() && this.statut === 'active') {
    this.statut = 'expiree';
    this.active = false;
  }
  
  // S'assurer qu'il n'y a qu'une seule carte principale
  if (this.cartePrincipale) {
    // Désactiver les autres cartes principales de cet utilisateur
    await this.constructor.updateMany(
      { 
        utilisateur: this.utilisateur, 
        _id: { $ne: this._id },
        cartePrincipale: true 
      },
      { cartePrincipale: false }
    );
  }
});

module.exports = mongoose.model('Carte', carteSchema);

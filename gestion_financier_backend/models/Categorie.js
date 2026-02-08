const mongoose = require('mongoose');

/**
 * Schéma pour le modèle Catégorie
 * Gère les catégories de dépenses et de revenus
 */
const categorieSchema = new mongoose.Schema({
  // Référence à l'utilisateur (null pour les catégories par défaut)
  utilisateur: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Utilisateur',
    default: null // null signifie que c'est une catégorie par défaut du système
  },
  
  // Informations de la catégorie
  nom: {
    type: String,
    required: [true, 'Le nom de la catégorie est requis'],
    trim: true
  },
  nomAnglais: {
    type: String,
    trim: true
  },
  
  // Type de catégorie
  type: {
    type: String,
    enum: ['depense', 'revenu', 'les_deux'],
    required: [true, 'Le type est requis']
  },
  
  // Apparence
  icone: {
    type: String,
    required: [true, 'L\'icône est requise']
  },
  couleur: {
    type: String,
    required: [true, 'La couleur est requise'],
    default: '#6C63FF'
  },
  
  // Sous-catégories
  sousCategories: [{
    nom: {
      type: String,
      trim: true
    },
    nomAnglais: {
      type: String,
      trim: true
    }
  }],
  
  // Ordre d'affichage
  ordre: {
    type: Number,
    default: 0
  },
  
  // Statut
  active: {
    type: Boolean,
    default: true
  },
  
  // Catégorie par défaut du système
  parDefaut: {
    type: Boolean,
    default: false
  },
  
  // Description
  description: {
    type: String,
    trim: true
  }
  
}, {
  timestamps: true
});

/**
 * Index pour améliorer les performances
 */
categorieSchema.index({ utilisateur: 1, type: 1 });
categorieSchema.index({ parDefaut: 1 });

/**
 * Méthode statique pour créer les catégories par défaut
 */
categorieSchema.statics.creerCategoriesParDefaut = async function() {
  const categoriesParDefaut = [
    // Catégories de dépenses
    { nom: 'Alimentation', nomAnglais: 'Food', type: 'depense', icone: '🍔', couleur: '#FF6B6B', parDefaut: true, ordre: 1 },
    { nom: 'Transport', nomAnglais: 'Transport', type: 'depense', icone: '🚗', couleur: '#4ECDC4', parDefaut: true, ordre: 2 },
    { nom: 'Logement', nomAnglais: 'Housing', type: 'depense', icone: '🏠', couleur: '#95E1D3', parDefaut: true, ordre: 3 },
    { nom: 'Santé', nomAnglais: 'Health', type: 'depense', icone: '🏥', couleur: '#F38181', parDefaut: true, ordre: 4 },
    { nom: 'Divertissement', nomAnglais: 'Entertainment', type: 'depense', icone: '🎬', couleur: '#AA96DA', parDefaut: true, ordre: 5 },
    { nom: 'Shopping', nomAnglais: 'Shopping', type: 'depense', icone: '🛍️', couleur: '#FCBAD3', parDefaut: true, ordre: 6 },
    { nom: 'Éducation', nomAnglais: 'Education', type: 'depense', icone: '📚', couleur: '#A8D8EA', parDefaut: true, ordre: 7 },
    { nom: 'Factures', nomAnglais: 'Bills', type: 'depense', icone: '📄', couleur: '#FFD93D', parDefaut: true, ordre: 8 },
    { nom: 'Abonnements', nomAnglais: 'Subscriptions', type: 'depense', icone: '📱', couleur: '#6BCB77', parDefaut: true, ordre: 9 },
    { nom: 'Autre', nomAnglais: 'Other', type: 'depense', icone: '📦', couleur: '#B8B5FF', parDefaut: true, ordre: 10 },
    
    // Catégories de revenus
    { nom: 'Salaire', nomAnglais: 'Salary', type: 'revenu', icone: '💰', couleur: '#4CAF50', parDefaut: true, ordre: 11 },
    { nom: 'Business', nomAnglais: 'Business', type: 'revenu', icone: '💼', couleur: '#2196F3', parDefaut: true, ordre: 12 },
    { nom: 'Investissement', nomAnglais: 'Investment', type: 'revenu', icone: '📈', couleur: '#9C27B0', parDefaut: true, ordre: 13 },
    { nom: 'Cadeau', nomAnglais: 'Gift', type: 'revenu', icone: '🎁', couleur: '#FF9800', parDefaut: true, ordre: 14 },
    { nom: 'Freelance', nomAnglais: 'Freelance', type: 'revenu', icone: '💻', couleur: '#00BCD4', parDefaut: true, ordre: 15 },
    { nom: 'Autre', nomAnglais: 'Other', type: 'revenu', icone: '💵', couleur: '#607D8B', parDefaut: true, ordre: 16 }
  ];
  
  // Vérifier si les catégories par défaut existent déjà
  const count = await this.countDocuments({ parDefaut: true });
  if (count === 0) {
    await this.insertMany(categoriesParDefaut);
    console.log('✅ Catégories par défaut créées');
  }
};

module.exports = mongoose.model('Categorie', categorieSchema);

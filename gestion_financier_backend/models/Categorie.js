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
    { nom: 'Autre', nomAnglais: 'Other', type: 'revenu', icone: '💵', couleur: '#607D8B', parDefaut: true, ordre: 16 },
    { nom: 'Bonus', nomAnglais: 'Bonus', type: 'revenu', icone: '🏅', couleur: '#22C55E', parDefaut: true, ordre: 17 },
    { nom: 'Remboursement', nomAnglais: 'Refund', type: 'revenu', icone: '🔁', couleur: '#06B6D4', parDefaut: true, ordre: 18 },
    { nom: 'Vente', nomAnglais: 'Sales', type: 'revenu', icone: '🏷️', couleur: '#3B82F6', parDefaut: true, ordre: 19 },
    { nom: 'Location', nomAnglais: 'Rent', type: 'revenu', icone: '🏘️', couleur: '#14B8A6', parDefaut: true, ordre: 20 },
    { nom: 'Intérêts', nomAnglais: 'Interest', type: 'revenu', icone: '📊', couleur: '#8B5CF6', parDefaut: true, ordre: 21 },
    { nom: 'Dividendes', nomAnglais: 'Dividends', type: 'revenu', icone: '💹', couleur: '#EC4899', parDefaut: true, ordre: 22 },
    { nom: 'Aide Sociale', nomAnglais: 'Social Assistance', type: 'revenu', icone: '🤝', couleur: '#F59E0B', parDefaut: true, ordre: 23 }
  ];

  // Insérer les catégories par défaut manquantes même si la base contient déjà des catégories.
  // Cela permet d'ajouter de nouvelles catégories lors d'une mise à jour sans supprimer les existantes.
  let createdCount = 0;
  for (const categorie of categoriesParDefaut) {
    const exists = await this.exists({
      parDefaut: true,
      type: categorie.type,
      nom: categorie.nom,
    });

    if (!exists) {
      await this.create(categorie);
      createdCount += 1;
    } else {
      await this.updateOne(
        { parDefaut: true, type: categorie.type, nom: categorie.nom },
        {
          $set: {
            nomAnglais: categorie.nomAnglais,
            icone: categorie.icone,
            couleur: categorie.couleur,
            ordre: categorie.ordre,
          },
        }
      );
    }
  }

  if (createdCount > 0) {
    console.log(`✅ ${createdCount} catégorie(s) par défaut ajoutée(s)`);
  }
};

module.exports = mongoose.model('Categorie', categorieSchema);

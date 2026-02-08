const express = require('express');
const router = express.Router();
const {
  obtenirCategories,
  creerCategorie,
  mettreAJourCategorie,
  supprimerCategorie
} = require('../controllers/categorieController');
const { proteger } = require('../middleware/auth');

/**
 * Toutes les routes nécessitent une authentification
 */
router.use(proteger);

// @route   GET /api/categories
// @desc    Obtenir toutes les catégories (défaut + personnalisées)
// @access  Privé
router.get('/', obtenirCategories);

// @route   POST /api/categories
// @desc    Créer une nouvelle catégorie personnalisée
// @access  Privé
router.post('/', creerCategorie);

// @route   PUT /api/categories/:id
// @desc    Mettre à jour une catégorie personnalisée
// @access  Privé
router.put('/:id', mettreAJourCategorie);

// @route   DELETE /api/categories/:id
// @desc    Supprimer une catégorie personnalisée
// @access  Privé
router.delete('/:id', supprimerCategorie);

module.exports = router;

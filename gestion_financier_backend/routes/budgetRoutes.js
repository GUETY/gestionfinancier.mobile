const express = require('express');
const router = express.Router();
const {
  creerBudget,
  obtenirBudgets,
  obtenirBudget,
  mettreAJourBudget,
  supprimerBudget
} = require('../controllers/budgetController');
const { proteger } = require('../middleware/auth');

/**
 * Toutes les routes nécessitent une authentification
 */
router.use(proteger);

// @route   GET /api/budgets
// @desc    Obtenir tous les budgets de l'utilisateur
// @access  Privé
router.get('/', obtenirBudgets);

// @route   POST /api/budgets
// @desc    Créer un nouveau budget
// @access  Privé
router.post('/', creerBudget);

// @route   GET /api/budgets/:id
// @desc    Obtenir un budget par ID
// @access  Privé
router.get('/:id', obtenirBudget);

// @route   PUT /api/budgets/:id
// @desc    Mettre à jour un budget
// @access  Privé
router.put('/:id', mettreAJourBudget);

// @route   DELETE /api/budgets/:id
// @desc    Supprimer un budget
// @access  Privé
router.delete('/:id', supprimerBudget);

module.exports = router;

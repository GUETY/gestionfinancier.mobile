const express = require('express');
const router = express.Router();
const {
  creerTransaction,
  obtenirTransactions,
  obtenirTransaction,
  mettreAJourTransaction,
  supprimerTransaction,
  obtenirStatistiques
} = require('../controllers/transactionController');
const { proteger } = require('../middleware/auth');

/**
 * Toutes les routes nécessitent une authentification
 */
router.use(proteger);

// @route   GET /api/transactions/statistiques/resume
// @desc    Obtenir les statistiques des transactions
// @access  Privé
router.get('/statistiques/resume', obtenirStatistiques);

// @route   GET /api/transactions
// @desc    Obtenir toutes les transactions de l'utilisateur
// @access  Privé
router.get('/', obtenirTransactions);

// @route   POST /api/transactions
// @desc    Créer une nouvelle transaction
// @access  Privé
router.post('/', creerTransaction);

// @route   GET /api/transactions/:id
// @desc    Obtenir une transaction par ID
// @access  Privé
router.get('/:id', obtenirTransaction);

// @route   PUT /api/transactions/:id
// @desc    Mettre à jour une transaction
// @access  Privé
router.put('/:id', mettreAJourTransaction);

// @route   DELETE /api/transactions/:id
// @desc    Supprimer une transaction
// @access  Privé
router.delete('/:id', supprimerTransaction);

module.exports = router;

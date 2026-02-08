const express = require('express');
const router = express.Router();
const {
  creerObjectif,
  obtenirObjectifs,
  obtenirObjectif,
  mettreAJourObjectif,
  supprimerObjectif,
  ajouterContribution
} = require('../controllers/objectifEpargneController');
const { proteger } = require('../middleware/auth');

/**
 * Toutes les routes nécessitent une authentification
 */
router.use(proteger);

// @route   GET /api/objectifs
// @desc    Obtenir tous les objectifs de l'utilisateur
// @access  Privé
router.get('/', obtenirObjectifs);

// @route   POST /api/objectifs
// @desc    Créer un nouvel objectif d'épargne
// @access  Privé
router.post('/', creerObjectif);

// @route   GET /api/objectifs/:id
// @desc    Obtenir un objectif par ID
// @access  Privé
router.get('/:id', obtenirObjectif);

// @route   PUT /api/objectifs/:id
// @desc    Mettre à jour un objectif
// @access  Privé
router.put('/:id', mettreAJourObjectif);

// @route   DELETE /api/objectifs/:id
// @desc    Supprimer un objectif
// @access  Privé
router.delete('/:id', supprimerObjectif);

// @route   POST /api/objectifs/:id/contributions
// @desc    Ajouter une contribution à un objectif
// @access  Privé
router.post('/:id/contributions', ajouterContribution);

module.exports = router;

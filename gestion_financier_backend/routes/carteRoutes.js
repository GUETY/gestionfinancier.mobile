const express = require('express');
const router = express.Router();
const {
  creerCarte,
  obtenirCartes,
  obtenirCarte,
  mettreAJourCarte,
  supprimerCarte,
  definirCartePrincipale
} = require('../controllers/carteController');
const { proteger } = require('../middleware/auth');

/**
 * Toutes les routes nécessitent une authentification
 */
router.use(proteger);

// @route   GET /api/cartes
// @desc    Obtenir toutes les cartes de l'utilisateur
// @access  Privé
router.get('/', obtenirCartes);

// @route   POST /api/cartes
// @desc    Créer une nouvelle carte
// @access  Privé
router.post('/', creerCarte);

// @route   GET /api/cartes/:id
// @desc    Obtenir une carte par ID
// @access  Privé
router.get('/:id', obtenirCarte);

// @route   PUT /api/cartes/:id
// @desc    Mettre à jour une carte
// @access  Privé
router.put('/:id', mettreAJourCarte);

// @route   PUT /api/cartes/:id/principale
// @desc    Définir une carte comme principale
// @access  Privé
router.put('/:id/principale', definirCartePrincipale);

// @route   DELETE /api/cartes/:id
// @desc    Supprimer une carte
// @access  Privé
router.delete('/:id', supprimerCarte);

module.exports = router;

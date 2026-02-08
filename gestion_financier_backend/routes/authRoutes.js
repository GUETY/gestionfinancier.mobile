const express = require('express');
const router = express.Router();
const {
  inscription,
  connexion,
  obtenirProfil,
  motDePasseOublie,
  reinitialiserMotDePasse,
  modifierMotDePasse
} = require('../controllers/authController');
const { proteger } = require('../middleware/auth');

/**
 * Routes publiques (sans authentification)
 */

// @route   POST /api/auth/inscription
// @desc    Inscription d'un nouvel utilisateur
// @access  Public
router.post('/inscription', inscription);

// @route   POST /api/auth/connexion
// @desc    Connexion d'un utilisateur
// @access  Public
router.post('/connexion', connexion);

// @route   POST /api/auth/mot-de-passe-oublie
// @desc    Demande de réinitialisation du mot de passe
// @access  Public
router.post('/mot-de-passe-oublie', motDePasseOublie);

// @route   POST /api/auth/reinitialiser-mot-de-passe/:token
// @desc    Réinitialiser le mot de passe avec le token
// @access  Public
router.post('/reinitialiser-mot-de-passe/:token', reinitialiserMotDePasse);

/**
 * Routes protégées (nécessitent une authentification)
 */

// @route   GET /api/auth/profil
// @desc    Obtenir le profil de l'utilisateur connecté
// @access  Privé
router.get('/profil', proteger, obtenirProfil);

// @route   PUT /api/auth/modifier-mot-de-passe
// @desc    Modifier le mot de passe de l'utilisateur connecté
// @access  Privé
router.put('/modifier-mot-de-passe', proteger, modifierMotDePasse);

module.exports = router;

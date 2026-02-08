const express = require('express');
const router = express.Router();
const {
  mettreAJourProfil,
  mettreAJourParametres,
  gerer2FA,
  gererFaceID,
  supprimerCompte
} = require('../controllers/utilisateurController');
const { proteger } = require('../middleware/auth');

/**
 * Toutes les routes nécessitent une authentification
 */
router.use(proteger);

// @route   PUT /api/utilisateurs/profil
// @desc    Mettre à jour le profil de l'utilisateur
// @access  Privé
router.put('/profil', mettreAJourProfil);

// @route   PUT /api/utilisateurs/parametres
// @desc    Mettre à jour les paramètres de l'utilisateur
// @access  Privé
router.put('/parametres', mettreAJourParametres);

// @route   PUT /api/utilisateurs/2fa
// @desc    Activer/désactiver l'authentification à deux facteurs
// @access  Privé
router.put('/2fa', gerer2FA);

// @route   PUT /api/utilisateurs/face-id
// @desc    Activer/désactiver Face ID
// @access  Privé
router.put('/face-id', gererFaceID);

// @route   DELETE /api/utilisateurs/compte
// @desc    Supprimer le compte utilisateur
// @access  Privé
router.delete('/compte', supprimerCompte);

module.exports = router;

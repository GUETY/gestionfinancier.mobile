const express = require('express');
const router = express.Router();
const {
  obtenirNotifications,
  marquerCommeLue,
  marquerToutesCommeLues,
  supprimerNotification,
  supprimerNotificationsLues
} = require('../controllers/notificationController');
const { proteger } = require('../middleware/auth');

/**
 * Toutes les routes nécessitent une authentification
 */
router.use(proteger);

// @route   GET /api/notifications
// @desc    Obtenir toutes les notifications de l'utilisateur
// @access  Privé
router.get('/', obtenirNotifications);

// @route   PUT /api/notifications/tout-marquer-lue
// @desc    Marquer toutes les notifications comme lues
// @access  Privé
router.put('/tout-marquer-lue', marquerToutesCommeLues);

// @route   PUT /api/notifications/:id/lue
// @desc    Marquer une notification comme lue
// @access  Privé
router.put('/:id/lue', marquerCommeLue);

// @route   DELETE /api/notifications/supprimer-lues
// @desc    Supprimer toutes les notifications lues
// @access  Privé
router.delete('/supprimer-lues', supprimerNotificationsLues);

// @route   DELETE /api/notifications/:id
// @desc    Supprimer une notification
// @access  Privé
router.delete('/:id', supprimerNotification);

module.exports = router;

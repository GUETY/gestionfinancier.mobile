const { Notification } = require('../models');

/**
 * @desc    Obtenir toutes les notifications de l'utilisateur
 * @route   GET /api/notifications
 * @access  Privé
 */
const obtenirNotifications = async (req, res) => {
  try {
    const { lue, type, page = 1, limit = 20 } = req.query;
    
    const query = { utilisateur: req.utilisateur.id };
    if (lue !== undefined) query.lue = lue === 'true';
    if (type) query.type = type;
    
    const notifications = await Notification.find(query)
      .sort({ createdAt: -1 })
      .limit(limit * 1)
      .skip((page - 1) * limit);
    
    const total = await Notification.countDocuments(query);
    const nonLues = await Notification.compterNonLues(req.utilisateur.id);
    
    res.status(200).json({
      succes: true,
      total,
      nonLues,
      page: Number(page),
      pages: Math.ceil(total / limit),
      notifications
    });
  } catch (error) {
    res.status(500).json({
      succes: false,
      message: 'Erreur lors de la récupération des notifications',
      erreur: error.message
    });
  }
};

/**
 * @desc    Marquer une notification comme lue
 * @route   PUT /api/notifications/:id/lue
 * @access  Privé
 */
const marquerCommeLue = async (req, res) => {
  try {
    const notification = await Notification.findOne({
      _id: req.params.id,
      utilisateur: req.utilisateur.id
    });
    
    if (!notification) {
      return res.status(404).json({
        succes: false,
        message: 'Notification non trouvée'
      });
    }
    
    await notification.marquerCommeLue();
    
    res.status(200).json({
      succes: true,
      message: 'Notification marquée comme lue',
      notification
    });
  } catch (error) {
    res.status(500).json({
      succes: false,
      message: 'Erreur lors de la mise à jour de la notification',
      erreur: error.message
    });
  }
};

/**
 * @desc    Marquer toutes les notifications comme lues
 * @route   PUT /api/notifications/tout-marquer-lue
 * @access  Privé
 */
const marquerToutesCommeLues = async (req, res) => {
  try {
    await Notification.marquerToutesCommeLues(req.utilisateur.id);
    
    res.status(200).json({
      succes: true,
      message: 'Toutes les notifications ont été marquées comme lues'
    });
  } catch (error) {
    res.status(500).json({
      succes: false,
      message: 'Erreur lors de la mise à jour des notifications',
      erreur: error.message
    });
  }
};

/**
 * @desc    Supprimer une notification
 * @route   DELETE /api/notifications/:id
 * @access  Privé
 */
const supprimerNotification = async (req, res) => {
  try {
    const notification = await Notification.findOne({
      _id: req.params.id,
      utilisateur: req.utilisateur.id
    });
    
    if (!notification) {
      return res.status(404).json({
        succes: false,
        message: 'Notification non trouvée'
      });
    }
    
    await notification.deleteOne();
    
    res.status(200).json({
      succes: true,
      message: 'Notification supprimée avec succès'
    });
  } catch (error) {
    res.status(500).json({
      succes: false,
      message: 'Erreur lors de la suppression de la notification',
      erreur: error.message
    });
  }
};

/**
 * @desc    Supprimer toutes les notifications lues
 * @route   DELETE /api/notifications/supprimer-lues
 * @access  Privé
 */
const supprimerNotificationsLues = async (req, res) => {
  try {
    const resultat = await Notification.deleteMany({
      utilisateur: req.utilisateur.id,
      lue: true
    });
    
    res.status(200).json({
      succes: true,
      message: `${resultat.deletedCount} notifications supprimées`
    });
  } catch (error) {
    res.status(500).json({
      succes: false,
      message: 'Erreur lors de la suppression des notifications',
      erreur: error.message
    });
  }
};

module.exports = {
  obtenirNotifications,
  marquerCommeLue,
  marquerToutesCommeLues,
  supprimerNotification,
  supprimerNotificationsLues
};

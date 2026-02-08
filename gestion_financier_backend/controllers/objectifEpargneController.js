const { ObjectifEpargne, Notification } = require('../models');

/**
 * @desc    Créer un nouvel objectif d'épargne
 * @route   POST /api/objectifs
 * @access  Privé
 */
const creerObjectif = async (req, res) => {
  try {
    req.body.utilisateur = req.utilisateur.id;
    
    const objectif = await ObjectifEpargne.create(req.body);
    
    res.status(201).json({
      succes: true,
      message: 'Objectif d\'épargne créé avec succès',
      objectif
    });
  } catch (error) {
    res.status(500).json({
      succes: false,
      message: 'Erreur lors de la création de l\'objectif',
      erreur: error.message
    });
  }
};

/**
 * @desc    Obtenir tous les objectifs de l'utilisateur
 * @route   GET /api/objectifs
 * @access  Privé
 */
const obtenirObjectifs = async (req, res) => {
  try {
    const { statut, actif } = req.query;
    
    const query = { utilisateur: req.utilisateur.id };
    if (statut) query.statut = statut;
    if (actif !== undefined) query.actif = actif === 'true';
    
    const objectifs = await ObjectifEpargne.find(query).sort({ dateDebut: -1 });
    
    res.status(200).json({
      succes: true,
      nombre: objectifs.length,
      objectifs
    });
  } catch (error) {
    res.status(500).json({
      succes: false,
      message: 'Erreur lors de la récupération des objectifs',
      erreur: error.message
    });
  }
};

/**
 * @desc    Obtenir un objectif par ID
 * @route   GET /api/objectifs/:id
 * @access  Privé
 */
const obtenirObjectif = async (req, res) => {
  try {
    const objectif = await ObjectifEpargne.findOne({
      _id: req.params.id,
      utilisateur: req.utilisateur.id
    });
    
    if (!objectif) {
      return res.status(404).json({
        succes: false,
        message: 'Objectif non trouvé'
      });
    }
    
    res.status(200).json({
      succes: true,
      objectif
    });
  } catch (error) {
    res.status(500).json({
      succes: false,
      message: 'Erreur lors de la récupération de l\'objectif',
      erreur: error.message
    });
  }
};

/**
 * @desc    Mettre à jour un objectif
 * @route   PUT /api/objectifs/:id
 * @access  Privé
 */
const mettreAJourObjectif = async (req, res) => {
  try {
    let objectif = await ObjectifEpargne.findOne({
      _id: req.params.id,
      utilisateur: req.utilisateur.id
    });
    
    if (!objectif) {
      return res.status(404).json({
        succes: false,
        message: 'Objectif non trouvé'
      });
    }
    
    objectif = await ObjectifEpargne.findByIdAndUpdate(
      req.params.id,
      req.body,
      { new: true, runValidators: true }
    );
    
    res.status(200).json({
      succes: true,
      message: 'Objectif mis à jour avec succès',
      objectif
    });
  } catch (error) {
    res.status(500).json({
      succes: false,
      message: 'Erreur lors de la mise à jour de l\'objectif',
      erreur: error.message
    });
  }
};

/**
 * @desc    Supprimer un objectif
 * @route   DELETE /api/objectifs/:id
 * @access  Privé
 */
const supprimerObjectif = async (req, res) => {
  try {
    const objectif = await ObjectifEpargne.findOne({
      _id: req.params.id,
      utilisateur: req.utilisateur.id
    });
    
    if (!objectif) {
      return res.status(404).json({
        succes: false,
        message: 'Objectif non trouvé'
      });
    }
    
    await objectif.deleteOne();
    
    res.status(200).json({
      succes: true,
      message: 'Objectif supprimé avec succès'
    });
  } catch (error) {
    res.status(500).json({
      succes: false,
      message: 'Erreur lors de la suppression de l\'objectif',
      erreur: error.message
    });
  }
};

/**
 * @desc    Ajouter une contribution à un objectif
 * @route   POST /api/objectifs/:id/contributions
 * @access  Privé
 */
const ajouterContribution = async (req, res) => {
  try {
    const objectif = await ObjectifEpargne.findOne({
      _id: req.params.id,
      utilisateur: req.utilisateur.id
    });
    
    if (!objectif) {
      return res.status(404).json({
        succes: false,
        message: 'Objectif non trouvé'
      });
    }
    
    const { montant, type, note } = req.body;
    
    objectif.ajouterContribution(montant, type, note);
    await objectif.save();
    
    // Créer une notification si l'objectif est atteint
    if (objectif.statut === 'atteint') {
      await Notification.creerObjectifAtteint(req.utilisateur.id, objectif);
    }
    
    res.status(200).json({
      succes: true,
      message: 'Contribution ajoutée avec succès',
      objectif
    });
  } catch (error) {
    res.status(500).json({
      succes: false,
      message: 'Erreur lors de l\'ajout de la contribution',
      erreur: error.message
    });
  }
};

module.exports = {
  creerObjectif,
  obtenirObjectifs,
  obtenirObjectif,
  mettreAJourObjectif,
  supprimerObjectif,
  ajouterContribution
};

const { Carte } = require('../models');

/**
 * @desc    Créer une nouvelle carte
 * @route   POST /api/cartes
 * @access  Privé
 */
const creerCarte = async (req, res) => {
  try {
    req.body.utilisateur = req.utilisateur.id;
    
    // Masquer le numéro de carte si fourni
    if (req.body.numeroComplet) {
      req.body.numeroMasque = Carte.masquerNumero(req.body.numeroComplet);
      delete req.body.numeroComplet; // Ne pas sauvegarder le numéro complet
    }
    
    const carte = await Carte.create(req.body);
    
    res.status(201).json({
      succes: true,
      message: 'Carte créée avec succès',
      carte
    });
  } catch (error) {
    res.status(500).json({
      succes: false,
      message: 'Erreur lors de la création de la carte',
      erreur: error.message
    });
  }
};

/**
 * @desc    Obtenir toutes les cartes de l'utilisateur
 * @route   GET /api/cartes
 * @access  Privé
 */
const obtenirCartes = async (req, res) => {
  try {
    const { active, type } = req.query;
    
    const query = { utilisateur: req.utilisateur.id };
    if (active !== undefined) query.active = active === 'true';
    if (type) query.type = type;
    
    const cartes = await Carte.find(query).sort({ cartePrincipale: -1, createdAt: -1 });
    
    res.status(200).json({
      succes: true,
      nombre: cartes.length,
      cartes
    });
  } catch (error) {
    res.status(500).json({
      succes: false,
      message: 'Erreur lors de la récupération des cartes',
      erreur: error.message
    });
  }
};

/**
 * @desc    Obtenir une carte par ID
 * @route   GET /api/cartes/:id
 * @access  Privé
 */
const obtenirCarte = async (req, res) => {
  try {
    const carte = await Carte.findOne({
      _id: req.params.id,
      utilisateur: req.utilisateur.id
    });
    
    if (!carte) {
      return res.status(404).json({
        succes: false,
        message: 'Carte non trouvée'
      });
    }
    
    res.status(200).json({
      succes: true,
      carte
    });
  } catch (error) {
    res.status(500).json({
      succes: false,
      message: 'Erreur lors de la récupération de la carte',
      erreur: error.message
    });
  }
};

/**
 * @desc    Mettre à jour une carte
 * @route   PUT /api/cartes/:id
 * @access  Privé
 */
const mettreAJourCarte = async (req, res) => {
  try {
    let carte = await Carte.findOne({
      _id: req.params.id,
      utilisateur: req.utilisateur.id
    });
    
    if (!carte) {
      return res.status(404).json({
        succes: false,
        message: 'Carte non trouvée'
      });
    }
    
    carte = await Carte.findByIdAndUpdate(
      req.params.id,
      req.body,
      { new: true, runValidators: true }
    );
    
    res.status(200).json({
      succes: true,
      message: 'Carte mise à jour avec succès',
      carte
    });
  } catch (error) {
    res.status(500).json({
      succes: false,
      message: 'Erreur lors de la mise à jour de la carte',
      erreur: error.message
    });
  }
};

/**
 * @desc    Supprimer une carte
 * @route   DELETE /api/cartes/:id
 * @access  Privé
 */
const supprimerCarte = async (req, res) => {
  try {
    const carte = await Carte.findOne({
      _id: req.params.id,
      utilisateur: req.utilisateur.id
    });
    
    if (!carte) {
      return res.status(404).json({
        succes: false,
        message: 'Carte non trouvée'
      });
    }
    
    await carte.deleteOne();
    
    res.status(200).json({
      succes: true,
      message: 'Carte supprimée avec succès'
    });
  } catch (error) {
    res.status(500).json({
      succes: false,
      message: 'Erreur lors de la suppression de la carte',
      erreur: error.message
    });
  }
};

/**
 * @desc    Définir une carte comme principale
 * @route   PUT /api/cartes/:id/principale
 * @access  Privé
 */
const definirCartePrincipale = async (req, res) => {
  try {
    const carte = await Carte.findOne({
      _id: req.params.id,
      utilisateur: req.utilisateur.id
    });
    
    if (!carte) {
      return res.status(404).json({
        succes: false,
        message: 'Carte non trouvée'
      });
    }
    
    carte.cartePrincipale = true;
    await carte.save(); // Le hook pre-save va désactiver les autres cartes principales
    
    res.status(200).json({
      succes: true,
      message: 'Carte définie comme principale',
      carte
    });
  } catch (error) {
    res.status(500).json({
      succes: false,
      message: 'Erreur lors de la définition de la carte principale',
      erreur: error.message
    });
  }
};

module.exports = {
  creerCarte,
  obtenirCartes,
  obtenirCarte,
  mettreAJourCarte,
  supprimerCarte,
  definirCartePrincipale
};

const { Categorie } = require('../models');

/**
 * @desc    Obtenir toutes les catégories (défaut + personnalisées)
 * @route   GET /api/categories
 * @access  Privé
 */
const obtenirCategories = async (req, res) => {
  try {
    const { type } = req.query;
    
    // Récupérer les catégories par défaut et celles de l'utilisateur
    const query = {
      $or: [
        { parDefaut: true },
        { utilisateur: req.utilisateur.id }
      ]
    };
    
    if (type) {
      query.$or.forEach(condition => {
        condition.type = type;
      });
    }
    
    const categories = await Categorie.find(query).sort({ ordre: 1, nom: 1 });
    
    res.status(200).json({
      succes: true,
      nombre: categories.length,
      categories
    });
  } catch (error) {
    res.status(500).json({
      succes: false,
      message: 'Erreur lors de la récupération des catégories',
      erreur: error.message
    });
  }
};

/**
 * @desc    Créer une nouvelle catégorie personnalisée
 * @route   POST /api/categories
 * @access  Privé
 */
const creerCategorie = async (req, res) => {
  try {
    req.body.utilisateur = req.utilisateur.id;
    req.body.parDefaut = false; // Les catégories créées par l'utilisateur ne sont pas par défaut
    
    const categorie = await Categorie.create(req.body);
    
    res.status(201).json({
      succes: true,
      message: 'Catégorie créée avec succès',
      categorie
    });
  } catch (error) {
    res.status(500).json({
      succes: false,
      message: 'Erreur lors de la création de la catégorie',
      erreur: error.message
    });
  }
};

/**
 * @desc    Mettre à jour une catégorie personnalisée
 * @route   PUT /api/categories/:id
 * @access  Privé
 */
const mettreAJourCategorie = async (req, res) => {
  try {
    // Seules les catégories personnalisées peuvent être modifiées
    let categorie = await Categorie.findOne({
      _id: req.params.id,
      utilisateur: req.utilisateur.id,
      parDefaut: false
    });
    
    if (!categorie) {
      return res.status(404).json({
        succes: false,
        message: 'Catégorie non trouvée ou non modifiable'
      });
    }
    
    categorie = await Categorie.findByIdAndUpdate(
      req.params.id,
      req.body,
      { new: true, runValidators: true }
    );
    
    res.status(200).json({
      succes: true,
      message: 'Catégorie mise à jour avec succès',
      categorie
    });
  } catch (error) {
    res.status(500).json({
      succes: false,
      message: 'Erreur lors de la mise à jour de la catégorie',
      erreur: error.message
    });
  }
};

/**
 * @desc    Supprimer une catégorie personnalisée
 * @route   DELETE /api/categories/:id
 * @access  Privé
 */
const supprimerCategorie = async (req, res) => {
  try {
    const categorie = await Categorie.findOne({
      _id: req.params.id,
      utilisateur: req.utilisateur.id,
      parDefaut: false
    });
    
    if (!categorie) {
      return res.status(404).json({
        succes: false,
        message: 'Catégorie non trouvée ou non supprimable'
      });
    }
    
    // TODO: Vérifier si des transactions utilisent cette catégorie
    
    await categorie.deleteOne();
    
    res.status(200).json({
      succes: true,
      message: 'Catégorie supprimée avec succès'
    });
  } catch (error) {
    res.status(500).json({
      succes: false,
      message: 'Erreur lors de la suppression de la catégorie',
      erreur: error.message
    });
  }
};

module.exports = {
  obtenirCategories,
  creerCategorie,
  mettreAJourCategorie,
  supprimerCategorie
};

const { Budget } = require('../models');

/**
 * @desc    Créer un nouveau budget
 * @route   POST /api/budgets
 * @access  Privé
 */
const creerBudget = async (req, res) => {
  try {
    req.body.utilisateur = req.utilisateur.id;
    
    const budget = await Budget.create(req.body);
    await budget.populate('categorie');
    
    res.status(201).json({
      succes: true,
      message: 'Budget créé avec succès',
      budget
    });
  } catch (error) {
    res.status(500).json({
      succes: false,
      message: 'Erreur lors de la création du budget',
      erreur: error.message
    });
  }
};

/**
 * @desc    Obtenir tous les budgets de l'utilisateur
 * @route   GET /api/budgets
 * @access  Privé
 */
const obtenirBudgets = async (req, res) => {
  try {
    const { actif, statut } = req.query;
    
    const query = { utilisateur: req.utilisateur.id };
    if (actif !== undefined) query.actif = actif === 'true';
    if (statut) query.statut = statut;
    
    const budgets = await Budget.find(query)
      .populate('categorie')
      .sort({ dateDebut: -1 });
    
    res.status(200).json({
      succes: true,
      nombre: budgets.length,
      budgets
    });
  } catch (error) {
    res.status(500).json({
      succes: false,
      message: 'Erreur lors de la récupération des budgets',
      erreur: error.message
    });
  }
};

/**
 * @desc    Obtenir un budget par ID
 * @route   GET /api/budgets/:id
 * @access  Privé
 */
const obtenirBudget = async (req, res) => {
  try {
    const budget = await Budget.findOne({
      _id: req.params.id,
      utilisateur: req.utilisateur.id
    }).populate('categorie');
    
    if (!budget) {
      return res.status(404).json({
        succes: false,
        message: 'Budget non trouvé'
      });
    }
    
    res.status(200).json({
      succes: true,
      budget
    });
  } catch (error) {
    res.status(500).json({
      succes: false,
      message: 'Erreur lors de la récupération du budget',
      erreur: error.message
    });
  }
};

/**
 * @desc    Mettre à jour un budget
 * @route   PUT /api/budgets/:id
 * @access  Privé
 */
const mettreAJourBudget = async (req, res) => {
  try {
    let budget = await Budget.findOne({
      _id: req.params.id,
      utilisateur: req.utilisateur.id
    });
    
    if (!budget) {
      return res.status(404).json({
        succes: false,
        message: 'Budget non trouvé'
      });
    }
    
    budget = await Budget.findByIdAndUpdate(
      req.params.id,
      req.body,
      { new: true, runValidators: true }
    ).populate('categorie');
    
    res.status(200).json({
      succes: true,
      message: 'Budget mis à jour avec succès',
      budget
    });
  } catch (error) {
    res.status(500).json({
      succes: false,
      message: 'Erreur lors de la mise à jour du budget',
      erreur: error.message
    });
  }
};

/**
 * @desc    Supprimer un budget
 * @route   DELETE /api/budgets/:id
 * @access  Privé
 */
const supprimerBudget = async (req, res) => {
  try {
    const budget = await Budget.findOne({
      _id: req.params.id,
      utilisateur: req.utilisateur.id
    });
    
    if (!budget) {
      return res.status(404).json({
        succes: false,
        message: 'Budget non trouvé'
      });
    }
    
    await budget.deleteOne();
    
    res.status(200).json({
      succes: true,
      message: 'Budget supprimé avec succès'
    });
  } catch (error) {
    res.status(500).json({
      succes: false,
      message: 'Erreur lors de la suppression du budget',
      erreur: error.message
    });
  }
};

module.exports = {
  creerBudget,
  obtenirBudgets,
  obtenirBudget,
  mettreAJourBudget,
  supprimerBudget
};

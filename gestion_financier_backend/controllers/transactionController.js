const { Transaction, Budget, Notification } = require('../models');

/**
 * @desc    Créer une nouvelle transaction
 * @route   POST /api/transactions
 * @access  Privé
 */
const creerTransaction = async (req, res) => {
  console.log('💰 Controller creerTransaction appelé');
  console.log('Utilisateur:', req.utilisateur ? req.utilisateur.id : 'non défini');
  console.log('Body:', req.body);
  try {
    // Ajouter l'utilisateur à la transaction
    req.body.utilisateur = req.utilisateur.id;
    console.log('➡️ Tentative de création de la transaction...');
    
    const transaction = await Transaction.create(req.body);
    console.log('✅ Transaction créée:', transaction._id);
    
    // Populer les références
    console.log('➡️ Population des références...');
    await transaction.populate('categorie carte');
    console.log('✅ Références populées');

    // Créer une notification à chaque nouvelle transaction (revenu ou dépense)
    const notificationTransaction = await Notification.creerNotificationTransaction(req.utilisateur.id, transaction);
    
    // Mettre à jour le budget associé si existe
    if (transaction.type === 'depense' && transaction.budget) {
      console.log('➡️ Mise à jour du budget...');
      const budget = await Budget.findById(transaction.budget);
      if (budget) {
        budget.montantDepense += transaction.montant;
        await budget.save();
        
        // Vérifier les alertes de budget
        const alertes = budget.verifierAlertes();
        if (alertes.length > 0) {
          // Créer des notifications pour chaque alerte
          for (const alerte of alertes) {
            await Notification.creerAlerteBudget(
              req.utilisateur.id,
              budget,
              alerte.pourcentage
            );
          }
        }
      }
    }
    
    console.log('✅ Transaction créée avec succès, envoi de la réponse');
    res.status(201).json({
      succes: true,
      message: 'Transaction créée avec succès',
      transaction,
      notification: notificationTransaction
    });
  } catch (error) {
    console.error('❌ Erreur dans creerTransaction:', error);
    res.status(500).json({
      succes: false,
      message: 'Erreur lors de la création de la transaction',
      erreur: error.message
    });
  }
};

/**
 * @desc    Obtenir toutes les transactions de l'utilisateur
 * @route   GET /api/transactions
 * @access  Privé
 */
const obtenirTransactions = async (req, res) => {
  try {
    const { type, categorie, dateDebut, dateFin, page = 1, limit = 20 } = req.query;
    
    // Construire la requête
    const query = { utilisateur: req.utilisateur.id };
    
    if (type) query.type = type;
    if (categorie) query.categorie = categorie;
    if (dateDebut || dateFin) {
      query.date = {};
      if (dateDebut) query.date.$gte = new Date(dateDebut);
      if (dateFin) query.date.$lte = new Date(dateFin);
    }
    
    // Exécuter la requête avec pagination
    const transactions = await Transaction.find(query)
      .populate('categorie carte')
      .sort({ date: -1 })
      .limit(limit * 1)
      .skip((page - 1) * limit);
    
    // Compter le total
    const total = await Transaction.countDocuments(query);
    
    res.status(200).json({
      succes: true,
      total,
      page: Number(page),
      pages: Math.ceil(total / limit),
      transactions
    });
  } catch (error) {
    res.status(500).json({
      succes: false,
      message: 'Erreur lors de la récupération des transactions',
      erreur: error.message
    });
  }
};

/**
 * @desc    Obtenir une transaction par ID
 * @route   GET /api/transactions/:id
 * @access  Privé
 */
const obtenirTransaction = async (req, res) => {
  try {
    const transaction = await Transaction.findOne({
      _id: req.params.id,
      utilisateur: req.utilisateur.id
    }).populate('categorie carte budget');
    
    if (!transaction) {
      return res.status(404).json({
        succes: false,
        message: 'Transaction non trouvée'
      });
    }
    
    res.status(200).json({
      succes: true,
      transaction
    });
  } catch (error) {
    res.status(500).json({
      succes: false,
      message: 'Erreur lors de la récupération de la transaction',
      erreur: error.message
    });
  }
};

/**
 * @desc    Mettre à jour une transaction
 * @route   PUT /api/transactions/:id
 * @access  Privé
 */
const mettreAJourTransaction = async (req, res) => {
  try {
    let transaction = await Transaction.findOne({
      _id: req.params.id,
      utilisateur: req.utilisateur.id
    });
    
    if (!transaction) {
      return res.status(404).json({
        succes: false,
        message: 'Transaction non trouvée'
      });
    }
    
    // Sauvegarder l'ancien montant pour ajuster le budget
    const ancienMontant = transaction.montant;
    const ancienBudget = transaction.budget;
    
    // Mettre à jour la transaction
    transaction = await Transaction.findByIdAndUpdate(
      req.params.id,
      req.body,
      { new: true, runValidators: true }
    ).populate('categorie carte');
    
    // Ajuster le budget si nécessaire
    if (transaction.type === 'depense' && ancienBudget) {
      const budget = await Budget.findById(ancienBudget);
      if (budget) {
        budget.montantDepense = budget.montantDepense - ancienMontant + transaction.montant;
        await budget.save();
      }
    }
    
    res.status(200).json({
      succes: true,
      message: 'Transaction mise à jour avec succès',
      transaction
    });
  } catch (error) {
    res.status(500).json({
      succes: false,
      message: 'Erreur lors de la mise à jour de la transaction',
      erreur: error.message
    });
  }
};

/**
 * @desc    Supprimer une transaction
 * @route   DELETE /api/transactions/:id
 * @access  Privé
 */
const supprimerTransaction = async (req, res) => {
  try {
    const transaction = await Transaction.findOne({
      _id: req.params.id,
      utilisateur: req.utilisateur.id
    });
    
    if (!transaction) {
      return res.status(404).json({
        succes: false,
        message: 'Transaction non trouvée'
      });
    }
    
    // Ajuster le budget si nécessaire
    if (transaction.type === 'depense' && transaction.budget) {
      const budget = await Budget.findById(transaction.budget);
      if (budget) {
        budget.montantDepense -= transaction.montant;
        await budget.save();
      }
    }
    
    await transaction.deleteOne();
    
    res.status(200).json({
      succes: true,
      message: 'Transaction supprimée avec succès'
    });
  } catch (error) {
    res.status(500).json({
      succes: false,
      message: 'Erreur lors de la suppression de la transaction',
      erreur: error.message
    });
  }
};

/**
 * @desc    Obtenir les statistiques des transactions
 * @route   GET /api/transactions/statistiques/resume
 * @access  Privé
 */
const obtenirStatistiques = async (req, res) => {
  try {
    const { periode = 'mois' } = req.query;
    
    // Définir la date de début selon la période
    let dateDebut = new Date();
    switch (periode) {
      case 'semaine':
        dateDebut.setDate(dateDebut.getDate() - 7);
        break;
      case 'mois':
        dateDebut.setMonth(dateDebut.getMonth() - 1);
        break;
      case 'annee':
        dateDebut.setFullYear(dateDebut.getFullYear() - 1);
        break;
    }
    
    // Calculer les revenus
    const revenus = await Transaction.aggregate([
      {
        $match: {
          utilisateur: req.utilisateur._id,
          type: 'revenu',
          date: { $gte: dateDebut }
        }
      },
      {
        $group: {
          _id: null,
          total: { $sum: '$montant' }
        }
      }
    ]);
    
    // Calculer les dépenses
    const depenses = await Transaction.aggregate([
      {
        $match: {
          utilisateur: req.utilisateur._id,
          type: 'depense',
          date: { $gte: dateDebut }
        }
      },
      {
        $group: {
          _id: null,
          total: { $sum: '$montant' }
        }
      }
    ]);
    
    // Statistiques par catégorie
    const parCategorie = await Transaction.aggregate([
      {
        $match: {
          utilisateur: req.utilisateur._id,
          date: { $gte: dateDebut }
        }
      },
      {
        $group: {
          _id: { categorie: '$categorie', type: '$type' },
          total: { $sum: '$montant' },
          nombre: { $sum: 1 }
        }
      },
      {
        $lookup: {
          from: 'categories',
          localField: '_id.categorie',
          foreignField: '_id',
          as: 'categorieInfo'
        }
      },
      {
        $unwind: '$categorieInfo'
      },
      {
        $sort: { total: -1 }
      }
    ]);
    
    const totalRevenus = revenus[0]?.total || 0;
    const totalDepenses = depenses[0]?.total || 0;
    const solde = totalRevenus - totalDepenses;
    
    res.status(200).json({
      succes: true,
      statistiques: {
        periode,
        totalRevenus,
        totalDepenses,
        solde,
        parCategorie
      }
    });
  } catch (error) {
    res.status(500).json({
      succes: false,
      message: 'Erreur lors du calcul des statistiques',
      erreur: error.message
    });
  }
};

module.exports = {
  creerTransaction,
  obtenirTransactions,
  obtenirTransaction,
  mettreAJourTransaction,
  supprimerTransaction,
  obtenirStatistiques
};

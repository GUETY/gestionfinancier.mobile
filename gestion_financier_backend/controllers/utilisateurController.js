const { Utilisateur } = require('../models');

/**
 * @desc    Mettre à jour le profil de l'utilisateur
 * @route   PUT /api/utilisateurs/profil
 * @access  Privé
 */
const mettreAJourProfil = async (req, res) => {
  try {
    console.log('📝 Mise à jour du profil pour utilisateur:', req.utilisateur.id);
    console.log('📦 Données reçues:', req.body);
    
    const champsAutorise = ['nom', 'prenom', 'email', 'telephone', 'dateNaissance', 'adresse', 'photoProfil', 'devise', 'langue'];
    const miseAJour = {};
    
    // Filtrer uniquement les champs autorisés
    Object.keys(req.body).forEach(key => {
      if (champsAutorise.includes(key)) {
        // Convertir la date de naissance si présente (format DD/MM/YYYY ou DD-MM-YYYY)
        if (key === 'dateNaissance' && req.body[key]) {
          const dateStr = req.body[key];
          // Vérifier que la date n'est pas vide ou invalide
          if (!dateStr || dateStr === 'Invalid Date' || dateStr === '') {
            return; // Ignorer les dates invalides
          }
          
          // Si c'est au format DD/MM/YYYY ou DD-MM-YYYY
          if (dateStr.includes('/') || dateStr.includes('-')) {
            const parts = dateStr.split(/[/-]/);
            if (parts.length === 3) {
              // Créer une date au format ISO (YYYY-MM-DD)
              const [jour, mois, annee] = parts;
              const dateObj = new Date(`${annee}-${mois}-${jour}`);
              // Vérifier que la date est valide
              if (!isNaN(dateObj.getTime())) {
                miseAJour[key] = dateObj;
              }
            }
          } else {
            // Sinon essayer de parser directement
            const dateObj = new Date(dateStr);
            if (!isNaN(dateObj.getTime())) {
              miseAJour[key] = dateObj;
            }
          }
        } else if (key !== 'dateNaissance') {
          miseAJour[key] = req.body[key];
        }
      }
    });
    
    console.log('✅ Champs à mettre à jour:', miseAJour);
    
    const utilisateur = await Utilisateur.findByIdAndUpdate(
      req.utilisateur.id,
      miseAJour,
      { new: true, runValidators: true }
    ).select('-motDePasse');
    
    if (!utilisateur) {
      return res.status(404).json({
        succes: false,
        message: 'Utilisateur non trouvé'
      });
    }
    
    console.log('✅ Profil mis à jour avec succès');
    
    res.status(200).json({
      succes: true,
      message: 'Profil mis à jour avec succès',
      utilisateur
    });
  } catch (error) {
    console.error('❌ Erreur mise à jour profil:', error);
    res.status(500).json({
      succes: false,
      message: 'Erreur lors de la mise à jour du profil',
      erreur: error.message
    });
  }
};

/**
 * @desc    Mettre à jour les paramètres de l'utilisateur
 * @route   PUT /api/utilisateurs/parametres
 * @access  Privé
 */
const mettreAJourParametres = async (req, res) => {
  try {
    const { devise, langue, theme, notifications } = req.body;
    
    const miseAJour = {};
    if (devise) miseAJour.devise = devise;
    if (langue) miseAJour.langue = langue;
    if (theme) miseAJour.theme = theme;
    if (notifications) miseAJour.notifications = notifications;
    
    const utilisateur = await Utilisateur.findByIdAndUpdate(
      req.utilisateur.id,
      miseAJour,
      { new: true, runValidators: true }
    );
    
    res.status(200).json({
      succes: true,
      message: 'Paramètres mis à jour avec succès',
      utilisateur
    });
  } catch (error) {
    res.status(500).json({
      succes: false,
      message: 'Erreur lors de la mise à jour des paramètres',
      erreur: error.message
    });
  }
};

/**
 * @desc    Activer/désactiver l'authentification à deux facteurs
 * @route   PUT /api/utilisateurs/2fa
 * @access  Privé
 */
const gerer2FA = async (req, res) => {
  try {
    const { active } = req.body;
    
    const utilisateur = await Utilisateur.findById(req.utilisateur.id);
    utilisateur.authentificationDeuxFacteurs.active = active;
    
    // TODO: Générer un secret pour 2FA si activé
    // if (active) {
    //   utilisateur.authentificationDeuxFacteurs.secret = generateSecret();
    // }
    
    await utilisateur.save();
    
    res.status(200).json({
      succes: true,
      message: `Authentification à deux facteurs ${active ? 'activée' : 'désactivée'}`,
      utilisateur
    });
  } catch (error) {
    res.status(500).json({
      succes: false,
      message: 'Erreur lors de la gestion du 2FA',
      erreur: error.message
    });
  }
};

/**
 * @desc    Activer/désactiver Face ID
 * @route   PUT /api/utilisateurs/face-id
 * @access  Privé
 */
const gererFaceID = async (req, res) => {
  try {
    const { active } = req.body;
    
    const utilisateur = await Utilisateur.findByIdAndUpdate(
      req.utilisateur.id,
      { faceIdActive: active },
      { new: true }
    );
    
    res.status(200).json({
      succes: true,
      message: `Face ID ${active ? 'activé' : 'désactivé'}`,
      utilisateur
    });
  } catch (error) {
    res.status(500).json({
      succes: false,
      message: 'Erreur lors de la gestion du Face ID',
      erreur: error.message
    });
  }
};

/**
 * @desc    Supprimer le compte utilisateur
 * @route   DELETE /api/utilisateurs/compte
 * @access  Privé
 */
const supprimerCompte = async (req, res) => {
  try {
    const { motDePasse } = req.body;
    
    // Vérifier le mot de passe avant suppression
    const utilisateur = await Utilisateur.findById(req.utilisateur.id).select('+motDePasse');
    
    const motDePasseValide = await utilisateur.comparerMotDePasse(motDePasse);
    
    if (!motDePasseValide) {
      return res.status(401).json({
        succes: false,
        message: 'Mot de passe incorrect'
      });
    }
    
    // TODO: Supprimer toutes les données associées (transactions, budgets, etc.)
    
    await Utilisateur.findByIdAndDelete(req.utilisateur.id);
    
    res.status(200).json({
      succes: true,
      message: 'Compte supprimé avec succès'
    });
  } catch (error) {
    res.status(500).json({
      succes: false,
      message: 'Erreur lors de la suppression du compte',
      erreur: error.message
    });
  }
};

module.exports = {
  mettreAJourProfil,
  mettreAJourParametres,
  gerer2FA,
  gererFaceID,
  supprimerCompte
};

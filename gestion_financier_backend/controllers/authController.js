const jwt = require('jsonwebtoken');
const crypto = require('crypto');
const { Utilisateur, Categorie } = require('../models');
const sendEmail = require('../utils/sendEmail');

/**
 * Générer un token JWT
 */
const genererToken = (id) => {
  return jwt.sign({ id }, process.env.JWT_SECRET, {
    expiresIn: '30d' // Token valide pendant 30 jours
  });
};

/**
 * @desc    Inscription d'un nouvel utilisateur
 * @route   POST /api/auth/inscription
 * @access  Public
 */
const inscription = async (req, res) => {
  try {
    const { nom, prenom, email, motDePasse, telephone } = req.body;
    
    // Vérifier si l'utilisateur existe déjà
    const utilisateurExiste = await Utilisateur.findOne({ email });
    if (utilisateurExiste) {
      return res.status(400).json({
        succes: false,
        message: 'Un compte existe déjà avec cet email'
      });
    }
    
    // Créer le nouvel utilisateur
    const utilisateur = await Utilisateur.create({
      nom,
      prenom,
      email,
      motDePasse,
      telephone
    });
    
    // Générer le token
    const token = genererToken(utilisateur._id);
    
    // Créer les catégories par défaut pour l'utilisateur (si elles n'existent pas)
    await Categorie.creerCategoriesParDefaut();

    // Envoi d'un email de bienvenue (best-effort: ne bloque pas l'inscription en cas d'erreur SMTP)
    try {
      const prenomAffiche = utilisateur.prenom || utilisateur.nom || 'Utilisateur';
      await sendEmail({
        to: utilisateur.email,
        subject: 'Bienvenue sur Gestion Financier',
        html: `
          <div style="font-family: Arial, sans-serif; background:#f6f8fc; padding:24px;">
            <div style="max-width:560px; margin:0 auto; background:#ffffff; border-radius:12px; padding:24px; border:1px solid #e5e7eb;">
              <h2 style="margin:0 0 12px 0; color:#0d59f2;">Félicitations ${prenomAffiche} !</h2>
              <p style="margin:0 0 12px 0; color:#111827; line-height:1.6;">
                Votre inscription sur <strong>Gestion Financier</strong> est réussie.
              </p>
              <p style="margin:0 0 12px 0; color:#111827; line-height:1.6;">
                Vous pouvez maintenant suivre vos revenus, vos dépenses, vos budgets et vos objectifs d'épargne en toute simplicité.
              </p>
              <p style="margin:16px 0 0 0; color:#6b7280; font-size:13px;">
                Merci pour votre confiance et bienvenue dans l'application.
              </p>
            </div>
          </div>
        `
      });
    } catch (mailError) {
      console.error('⚠️ Email de bienvenue non envoyé:', mailError.message);
    }
    
    res.status(201).json({
      succes: true,
      message: 'Inscription réussie',
      token,
      utilisateur: {
        id: utilisateur._id,
        nom: utilisateur.nom,
        prenom: utilisateur.prenom,
        email: utilisateur.email,
        telephone: utilisateur.telephone,
        photoProfil: utilisateur.photoProfil,
        devise: utilisateur.devise,
        langue: utilisateur.langue
      }
    });
  } catch (error) {
    res.status(500).json({
      succes: false,
      message: 'Erreur lors de l\'inscription',
      erreur: error.message
    });
  }
};

/**
 * @desc    Connexion d'un utilisateur
 * @route   POST /api/auth/connexion
 * @access  Public
 */
const connexion = async (req, res) => {
  try {
    const { email, motDePasse } = req.body;
    
    console.log('🔐 Tentative de connexion:', email);
    
    // Vérifier les champs requis
    if (!email || !motDePasse) {
      console.log('❌ Champs manquants');
      return res.status(400).json({
        succes: false,
        message: 'Email et mot de passe requis'
      });
    }
    
    // Trouver l'utilisateur avec le mot de passe
    const utilisateur = await Utilisateur.findOne({ email }).select('+motDePasse');
    
    if (!utilisateur) {
      console.log('❌ Utilisateur non trouvé:', email);
      return res.status(401).json({
        succes: false,
        message: 'Email ou mot de passe incorrect'
      });
    }
    
    console.log('✅ Utilisateur trouvé:', utilisateur.email);
    
    // Si le compte est lié à Google sans mot de passe local,
    // on initialise un mot de passe applicatif avec la saisie actuelle.
    if (!utilisateur.motDePasse && utilisateur.googleId) {
      utilisateur.motDePasse = motDePasse;
      utilisateur.derniereConnexion = new Date();
      await utilisateur.save();

      const token = genererToken(utilisateur._id);

      return res.status(200).json({
        succes: true,
        message: 'Connexion réussie',
        token,
        utilisateur: utilisateur.obtenirProfilPublic()
      });
    }

    // Vérifier le mot de passe
    const motDePasseValide = await utilisateur.comparerMotDePasse(motDePasse);
    
    console.log('🔑 Mot de passe valide:', motDePasseValide);
    
    if (!motDePasseValide) {
      console.log('❌ Mot de passe incorrect');
      return res.status(401).json({
        succes: false,
        message: 'Email ou mot de passe incorrect'
      });
    }
    
    console.log('📊 Vérification du statut du compte...');
    
    // Vérifier le statut du compte
    if (utilisateur.statut !== 'actif') {
      console.log('❌ Compte inactif:', utilisateur.statut);
      return res.status(403).json({
        succes: false,
        message: 'Votre compte est inactif ou suspendu'
      });
    }
    
    console.log('💾 Mise à jour de la dernière connexion...');
    
    // Mettre à jour la dernière connexion
    utilisateur.derniereConnexion = new Date();
    await utilisateur.save();
    
    console.log('🎫 Génération du token...');
    
    // Générer le token
    const token = genererToken(utilisateur._id);
    
    console.log('✅ Connexion réussie, envoi de la réponse');
    
    res.status(200).json({
      succes: true,
      message: 'Connexion réussie',
      token,
      utilisateur: utilisateur.obtenirProfilPublic()
    });
  } catch (error) {
    console.error('❌ Erreur dans connexion:', error);
    res.status(500).json({
      succes: false,
      message: 'Erreur lors de la connexion',
      erreur: error.message
    });
  }
};

/**
 * @desc    Obtenir le profil de l'utilisateur connecté
 * @route   GET /api/auth/profil
 * @access  Privé
 */
const obtenirProfil = async (req, res) => {
  try {
    const utilisateur = await Utilisateur.findById(req.utilisateur.id);
    
    res.status(200).json({
      succes: true,
      utilisateur
    });
  } catch (error) {
    res.status(500).json({
      succes: false,
      message: 'Erreur lors de la récupération du profil',
      erreur: error.message
    });
  }
};

/**
 * @desc    Demande de réinitialisation du mot de passe
 * @route   POST /api/auth/mot-de-passe-oublie
 * @access  Public
 */
const motDePasseOublie = async (req, res) => {
  try {
    const { email } = req.body;
    const emailNormalise = (email || '').toString().trim().toLowerCase();

    if (!emailNormalise) {
      return res.status(400).json({
        succes: false,
        message: 'Veuillez renseigner un email valide.'
      });
    }

    const utilisateur = await Utilisateur.findOne({ email: emailNormalise });

    if (!utilisateur) {
      return res.status(404).json({
        succes: false,
        message: 'Aucun compte trouvé avec cet email.'
      });
    }

    // Générer un token de réinitialisation
    const tokenReset = crypto.randomBytes(32).toString('hex');

    // Hasher le token et le sauvegarder
    utilisateur.tokenResetMotDePasse = crypto
      .createHash('sha256')
      .update(tokenReset)
      .digest('hex');

    // Définir l'expiration (10 minutes)
    utilisateur.dateExpirationTokenReset = Date.now() + 10 * 60 * 1000;

    await utilisateur.save();

    // Envoi de l'email avec le lien de réinitialisation
    const sendEmail = require('../utils/sendEmail');
    const baseUrl = `${req.protocol}://${req.get('host')}`;
    const resetUrl = `${baseUrl}/reset-password/${tokenReset}`;
    await sendEmail({
      to: utilisateur.email,
      subject: 'Réinitialisation de votre mot de passe',
      html: `
        <p>Bonjour,</p>
        <p>Vous avez demandé à réinitialiser votre mot de passe.</p>
        <p>Cliquez sur le lien ci-dessous pour choisir un nouveau mot de passe :</p>
        <a href="${resetUrl}">${resetUrl}</a>
        <p>Ce lien expire dans 10 minutes.</p>
        <p>Si vous n'êtes pas à l'origine de cette demande, ignorez cet email.</p>
      `
    });

    res.status(200).json({
      succes: true,
      message: 'Email de réinitialisation envoyé.'
    });
  } catch (error) {
    res.status(500).json({
      succes: false,
      message: 'Erreur lors de la demande de réinitialisation',
      erreur: error.message
    });
  }
};

/**
 * @desc    Réinitialiser le mot de passe
 * @route   POST /api/auth/reinitialiser-mot-de-passe/:token
 * @access  Public
 */
const reinitialiserMotDePasse = async (req, res) => {
  try {
    const { nouveauMotDePasse } = req.body;
    
    // Hasher le token de la requête
    const tokenResetHashe = crypto
      .createHash('sha256')
      .update(req.params.token)
      .digest('hex');
    
    // Trouver l'utilisateur avec ce token non expiré
    const utilisateur = await Utilisateur.findOne({
      tokenResetMotDePasse: tokenResetHashe,
      dateExpirationTokenReset: { $gt: Date.now() }
    });
    
    if (!utilisateur) {
      return res.status(400).json({
        succes: false,
        message: 'Token invalide ou expiré'
      });
    }
    
    // Mettre à jour le mot de passe
    utilisateur.motDePasse = nouveauMotDePasse;
    utilisateur.tokenResetMotDePasse = undefined;
    utilisateur.dateExpirationTokenReset = undefined;
    
    await utilisateur.save();
    
    // Générer un nouveau token de connexion
    const token = genererToken(utilisateur._id);
    
    res.status(200).json({
      succes: true,
      message: 'Mot de passe réinitialisé avec succès',
      token
    });
  } catch (error) {
    res.status(500).json({
      succes: false,
      message: 'Erreur lors de la réinitialisation',
      erreur: error.message
    });
  }
};

/**
 * @desc    Mettre à jour le mot de passe (utilisateur connecté)
 * @route   PUT /api/auth/modifier-mot-de-passe
 * @access  Privé
 */
const modifierMotDePasse = async (req, res) => {
  try {
    const { motDePasseActuel, nouveauMotDePasse } = req.body;
    
    // Récupérer l'utilisateur avec le mot de passe
    const utilisateur = await Utilisateur.findById(req.utilisateur.id).select('+motDePasse');
    
    // Vérifier le mot de passe actuel
    const motDePasseValide = await utilisateur.comparerMotDePasse(motDePasseActuel);
    
    if (!motDePasseValide) {
      return res.status(401).json({
        succes: false,
        message: 'Mot de passe actuel incorrect'
      });
    }
    
    // Mettre à jour le mot de passe
    utilisateur.motDePasse = nouveauMotDePasse;
    await utilisateur.save();
    
    // Générer un nouveau token
    const token = genererToken(utilisateur._id);
    
    res.status(200).json({
      succes: true,
      message: 'Mot de passe modifié avec succès',
      token
    });
  } catch (error) {
    res.status(500).json({
      succes: false,
      message: 'Erreur lors de la modification du mot de passe',
      erreur: error.message
    });
  }
};

module.exports = {
  inscription,
  connexion,
  obtenirProfil,
  motDePasseOublie,
  reinitialiserMotDePasse,
  modifierMotDePasse
};

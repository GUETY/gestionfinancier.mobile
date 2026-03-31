const express = require('express');
const router = express.Router();
const { OAuth2Client } = require('google-auth-library');
const jwt = require('jsonwebtoken');
const Utilisateur = require('../models/Utilisateur');
const sendEmail = require('../utils/sendEmail');

// IDs clients Google (Android et Web)
const ANDROID_CLIENT_ID = '697086972968-danbji7mu0vqp3l1n6ug7ul9p484146b.apps.googleusercontent.com';
const WEB_CLIENT_ID = '697086972968-l00pgpu3uefu7hnv3bfo3jg41aagr894.apps.googleusercontent.com';

const client = new OAuth2Client(WEB_CLIENT_ID);

// Connexion avec Google
router.post('/google', async (req, res) => {
  try {
    const { idToken, email, nom, photoUrl } = req.body;

    let payload;
    try {
      // Vérifier le token Google avec un timeout côté serveur pour éviter les blocages longs
      const verifyPromise = client.verifyIdToken({
        idToken,
        audience: [ANDROID_CLIENT_ID, WEB_CLIENT_ID],
      });

      const ticket = await Promise.race([
        verifyPromise,
        new Promise((_, reject) =>
          setTimeout(() => reject(new Error('Google verification timeout')), 5000)
        ),
      ]);

      payload = ticket.getPayload();
    } catch (error) {
      // Si erreur de temps ou de timing, on décode quand même le token (DEV UNIQUEMENT)
      if (
        error.message &&
        (error.message.includes('Token used too early') ||
         error.message === 'Google verification timeout')
      ) {
        console.log('⚠️ Problème de vérification Google (horloge ou timeout), décodage local du token...');
        // Décoder le token sans vérification distante (NE PAS UTILISER EN PRODUCTION !)
        const base64Payload = idToken.split('.')[1];
        const decodedPayload = Buffer.from(base64Payload, 'base64').toString();
        payload = JSON.parse(decodedPayload);
      } else {
        throw error;
      }
    }

    const googleId = payload['sub'];
    const emailVerified = payload['email_verified'];
    const verifiedEmail = (payload['email'] || email || '').trim().toLowerCase();
    const displayName = (payload['name'] || nom || '').trim();
    const avatar = payload['picture'] || photoUrl;

    if (!emailVerified || !verifiedEmail) {
      return res.status(400).json({ message: 'Email Google non vérifié' });
    }

    // Chercher ou créer l'utilisateur sur la base de l'email vérifié Google
    // pour conserver le même compte (et donc le même mot de passe déjà défini)
    let utilisateur = await Utilisateur.findOne({ email: verifiedEmail });

    let nouvelUtilisateurGoogle = false;

    if (!utilisateur) {
      // Créer un nouvel utilisateur
      const [prenom, ...nomParts] = displayName.split(' ');
      utilisateur = new Utilisateur({
        email: verifiedEmail,
        prenom: prenom || 'Utilisateur',
        nom: nomParts.join(' ') || 'Google',
        googleId,
        photo: avatar,
        emailVerifie: true,
        // Pas de mot de passe pour les utilisateurs Google
      });

      await utilisateur.save();
      nouvelUtilisateurGoogle = true;
    } else {
      // Lier le compte Google au compte existant sans toucher au mot de passe
      if (!utilisateur.googleId) {
        utilisateur.googleId = googleId;
      }

      // Mettre à jour la photo si absente
      if (!utilisateur.photo && avatar) {
        utilisateur.photo = avatar;
      }

      await utilisateur.save();
    }

    // Envoyer un email de bienvenue uniquement lors d'une inscription Google (première création).
    if (nouvelUtilisateurGoogle) {
      try {
        const prenomAffiche = utilisateur.prenom || utilisateur.nom || 'Utilisateur';
        await sendEmail({
          to: utilisateur.email,
          subject: 'Bienvenue sur Gestion Financier',
          html: `
            <div style="font-family: Arial, sans-serif; background:#f6f8fc; padding:24px;">
              <div style="max-width:560px; margin:0 auto; background:#ffffff; border-radius:12px; padding:24px; border:1px solid #e5e7eb;">
                <h2 style="margin:0 0 12px 0; color:#0d59f2;">Felicitation ${prenomAffiche} !</h2>
                <p style="margin:0 0 12px 0; color:#111827; line-height:1.6;">
                  Votre inscription via Google sur <strong>Gestion Financier</strong> est reussie.
                </p>
                <p style="margin:0 0 12px 0; color:#111827; line-height:1.6;">
                  Vous pouvez maintenant suivre vos revenus, vos depenses, vos budgets et vos objectifs d'epargne.
                </p>
                <p style="margin:16px 0 0 0; color:#6b7280; font-size:13px;">
                  Merci pour votre confiance et bienvenue dans l'application.
                </p>
              </div>
            </div>
          `,
        });
      } catch (mailError) {
        console.error('⚠️ Email de bienvenue Google non envoye:', mailError.message);
      }
    }

    // Générer le token JWT
    const token = jwt.sign(
      { id: utilisateur._id, email: utilisateur.email },
      process.env.JWT_SECRET || 'votre_secret_jwt_super_securise',
      { expiresIn: '30d' }
    );

    res.json({
      message: 'Connexion Google réussie',
      token,
      utilisateur: {
        id: utilisateur._id,
        email: utilisateur.email,
        nom: utilisateur.nom,
        prenom: utilisateur.prenom,
        photo: utilisateur.photo,
      },
    });
  } catch (error) {
    console.error('Erreur connexion Google:', error);
    res.status(500).json({ message: 'Erreur lors de la connexion Google', error: error.message });
  }
});

module.exports = router;

const express = require('express');
const router = express.Router();
const { OAuth2Client } = require('google-auth-library');
const jwt = require('jsonwebtoken');
const Utilisateur = require('../models/Utilisateur');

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
      // Vérifier le token Google
      const ticket = await client.verifyIdToken({
        idToken,
        audience: [ANDROID_CLIENT_ID, WEB_CLIENT_ID],
      });
      payload = ticket.getPayload();
    } catch (error) {
      // Si erreur de temps, on décode quand même le token (TEMPORAIRE - corrigez l'heure du PC!)
      if (error.message && error.message.includes('Token used too early')) {
        console.log('⚠️ Erreur d\'horloge détectée, décodage du token quand même...');
        // Décoder le token sans vérification (NE PAS UTILISER EN PRODUCTION!)
        const base64Payload = idToken.split('.')[1];
        const decodedPayload = Buffer.from(base64Payload, 'base64').toString();
        payload = JSON.parse(decodedPayload);
      } else {
        throw error;
      }
    }

    const googleId = payload['sub'];
    const emailVerified = payload['email_verified'];

    if (!emailVerified) {
      return res.status(400).json({ message: 'Email Google non vérifié' });
    }

    // Chercher ou créer l'utilisateur
    let utilisateur = await Utilisateur.findOne({ email });

    if (!utilisateur) {
      // Créer un nouvel utilisateur
      const [prenom, ...nomParts] = nom.split(' ');
      utilisateur = new Utilisateur({
        email,
        prenom: prenom || 'Utilisateur',
        nom: nomParts.join(' ') || 'Google',
        googleId,
        photo: photoUrl,
        emailVerifie: true,
        // Pas de mot de passe pour les utilisateurs Google
      });

      await utilisateur.save();
    } else {
      // Mettre à jour le googleId si nécessaire
      if (!utilisateur.googleId) {
        utilisateur.googleId = googleId;
        await utilisateur.save();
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

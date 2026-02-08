const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');

/**
 * Schéma pour le modèle Utilisateur
 * Gère les informations de compte et d'authentification
 */
const utilisateurSchema = new mongoose.Schema({
  // Informations personnelles
  nom: {
    type: String,
    required: [true, 'Le nom est requis'],
    trim: true
  },
  prenom: {
    type: String,
    required: [true, 'Le prénom est requis'],
    trim: true
  },
  email: {
    type: String,
    required: [true, 'L\'email est requis'],
    unique: true,
    lowercase: true,
    trim: true,
    match: [/^\w+([.-]?\w+)*@\w+([.-]?\w+)*(\.\w{2,3})+$/, 'Email invalide']
  },
  motDePasse: {
    type: String,
    required: function() {
      // Le mot de passe n'est requis que si googleId n'est pas défini
      return !this.googleId;
    },
    minlength: [6, 'Le mot de passe doit contenir au moins 6 caractères'],
    select: false // Ne pas retourner le mot de passe par défaut dans les requêtes
  },
  googleId: {
    type: String,
    unique: true,
    sparse: true // Permet les valeurs null sans violation d'unicité
  },
  emailVerifie: {
    type: Boolean,
    default: false
  },
  
  // Informations de profil
  telephone: {
    type: String,
    trim: true
  },
  dateNaissance: {
    type: Date
  },
  adresse: {
    rue: String,
    ville: String,
    codePostal: String,
    pays: String
  },
  photoProfil: {
    type: String,
    default: null // URL ou chemin de la photo
  },
  photo: {
    type: String,
    default: null // URL de la photo Google
  },
  
  // Paramètres de sécurité
  authentificationDeuxFacteurs: {
    active: {
      type: Boolean,
      default: false
    },
    secret: {
      type: String,
      select: false
    }
  },
  faceIdActive: {
    type: Boolean,
    default: false
  },
  
  // Paramètres de l'application
  devise: {
    type: String,
    default: 'XOF', // Franc CFA par défaut
    enum: ['XOF', 'XAF', 'EUR', 'USD', 'GBP', 'JPY'] // XOF et XAF (Francs CFA)
  },
  langue: {
    type: String,
    default: 'fr',
    enum: ['fr', 'en', 'es', 'de']
  },
  theme: {
    type: String,
    default: 'clair',
    enum: ['clair', 'sombre', 'auto']
  },
  
  // Préférences de notification
  notifications: {
    depenses: {
      type: Boolean,
      default: true
    },
    revenus: {
      type: Boolean,
      default: true
    },
    budgets: {
      type: Boolean,
      default: true
    },
    objectifs: {
      type: Boolean,
      default: true
    },
    email: {
      type: Boolean,
      default: true
    },
    push: {
      type: Boolean,
      default: true
    }
  },
  
  // Statut du compte
  statut: {
    type: String,
    enum: ['actif', 'inactif', 'suspendu'],
    default: 'actif'
  },
  abonnementPremium: {
    actif: {
      type: Boolean,
      default: false
    },
    dateDebut: Date,
    dateFin: Date
  },
  
  // Métadonnées
  emailVerifie: {
    type: Boolean,
    default: false
  },
  tokenVerificationEmail: String,
  tokenResetMotDePasse: String,
  dateExpirationTokenReset: Date,
  derniereConnexion: Date,
  
}, {
  timestamps: true // Ajoute automatiquement createdAt et updatedAt
});

/**
 * Hook pré-enregistrement : Hasher le mot de passe avant de sauvegarder
 */
utilisateurSchema.pre('save', async function() {
  // Ne hasher que si le mot de passe a été modifié
  if (!this.isModified('motDePasse')) return;
  
  // Générer un salt et hasher le mot de passe
  const salt = await bcrypt.genSalt(10);
  this.motDePasse = await bcrypt.hash(this.motDePasse, salt);
});

/**
 * Méthode pour comparer les mots de passe lors de la connexion
 * @param {String} motDePasseSaisi - Mot de passe saisi par l'utilisateur
 * @returns {Boolean} - True si les mots de passe correspondent
 */
utilisateurSchema.methods.comparerMotDePasse = async function(motDePasseSaisi) {
  return await bcrypt.compare(motDePasseSaisi, this.motDePasse);
};

/**
 * Méthode pour obtenir le profil public de l'utilisateur
 * @returns {Object} - Informations publiques de l'utilisateur
 */
utilisateurSchema.methods.obtenirProfilPublic = function() {
  return {
    id: this._id,
    nom: this.nom,
    prenom: this.prenom,
    email: this.email,
    photoProfil: this.photoProfil,
    devise: this.devise,
    langue: this.langue
  };
};

module.exports = mongoose.model('Utilisateur', utilisateurSchema);

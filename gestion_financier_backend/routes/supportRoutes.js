const express = require('express');
const router = express.Router();
const { envoyerMessageContact } = require('../controllers/supportController');
const { proteger } = require('../middleware/auth');

// @route   POST /api/support/contact
// @desc    Envoyer un message de contact
// @access  Privé
router.post('/contact', proteger, envoyerMessageContact);

module.exports = router;

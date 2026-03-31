const sendEmail = require('../utils/sendEmail');

const escapeHtml = (value) => {
  return String(value || '')
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;')
    .replaceAll("'", '&#39;');
};

/**
 * @desc    Envoyer un message de contact au support
 * @route   POST /api/support/contact
 * @access  Privé
 */
const envoyerMessageContact = async (req, res) => {
  try {
    const { sujet, message } = req.body;

    const sujetNettoye = (sujet || '').toString().trim();
    const messageNettoye = (message || '').toString().trim();

    if (!sujetNettoye || !messageNettoye) {
      return res.status(400).json({
        succes: false,
        message: 'Le sujet et le message sont obligatoires.'
      });
    }

    const supportEmail = process.env.SUPPORT_EMAIL || process.env.SMTP_USER;
    if (!supportEmail) {
      return res.status(500).json({
        succes: false,
        message: 'Adresse de support non configurée.'
      });
    }

    const utilisateur = req.utilisateur || {};
    const nomComplet = `${utilisateur.prenom || ''} ${utilisateur.nom || ''}`.trim() || 'Utilisateur';
    const userEmail = utilisateur.email || 'Email non disponible';

    await sendEmail({
      to: supportEmail,
      subject: `[Contact] ${sujetNettoye}`,
      html: `
        <div style="font-family:Arial,sans-serif;background:#f6f8fc;padding:24px;">
          <div style="max-width:640px;margin:0 auto;background:#ffffff;border-radius:12px;padding:24px;border:1px solid #e5e7eb;">
            <h2 style="margin:0 0 12px 0;color:#0d59f2;">Nouveau message de contact</h2>
            <p style="margin:0 0 6px 0;"><strong>Utilisateur:</strong> ${escapeHtml(nomComplet)}</p>
            <p style="margin:0 0 6px 0;"><strong>Email:</strong> ${escapeHtml(userEmail)}</p>
            <p style="margin:0 0 12px 0;"><strong>Sujet:</strong> ${escapeHtml(sujetNettoye)}</p>
            <div style="padding:12px;border-radius:8px;background:#f8fafc;border:1px solid #e2e8f0;white-space:pre-wrap;line-height:1.5;">
              ${escapeHtml(messageNettoye)}
            </div>
          </div>
        </div>
      `
    });

    return res.status(200).json({
      succes: true,
      message: 'Votre message a été envoyé au support.'
    });
  } catch (error) {
    return res.status(500).json({
      succes: false,
      message: 'Erreur lors de l\'envoi du message de contact.',
      erreur: error.message
    });
  }
};

module.exports = {
  envoyerMessageContact,
};

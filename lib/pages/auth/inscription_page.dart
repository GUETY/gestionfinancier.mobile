// lib/pages/auth/inscription_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import 'connexion_page.dart';
import 'succes_inscription_page.dart';

class InscriptionPage extends StatefulWidget {
  const InscriptionPage({super.key});

  @override
  State<InscriptionPage> createState() => _InscriptionPageState();
}

class _InscriptionPageState extends State<InscriptionPage> {
  bool _obscure = true;
  final _nomController = TextEditingController();
  final _emailController = TextEditingController();
  final _motDePasseController = TextEditingController();

  @override
  void dispose() {
    _nomController.dispose();
    _emailController.dispose();
    _motDePasseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101622),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Top App Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 8, 0, 0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const Expanded(
                      child: Text(
                        "S'inscrire",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'SpaceGrotesk',
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 48), // Pour équilibrer l'icône retour
                  ],
                ),
              ),
              // Headline & Hero Section
              Padding(
                padding: const EdgeInsets.only(top: 32, bottom: 16),
                child: Column(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0d59f2).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(32),
                        border: Border.all(
                          color: const Color(0xFF0d59f2).withOpacity(0.2),
                        ),
                      ),
                      child: const Center(
                        child: Icon(Icons.account_balance_wallet,
                            color: Color(0xFF0d59f2), size: 36),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      "Commencez votre voyage financier",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'SpaceGrotesk',
                        fontWeight: FontWeight.bold,
                        fontSize: 32,
                        color: Colors.white,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        "Rejoignez la gestion de finance premium et prenez le contrôle de votre avenir.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'SpaceGrotesk',
                          fontWeight: FontWeight.normal,
                          fontSize: 16,
                          color: Color(0xFF90a4cb),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Registration Form
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Nom complet
                    const Padding(
                      padding: EdgeInsets.only(left: 8, bottom: 4, top: 12),
                      child: Text(
                        "Nom complet",
                        style: TextStyle(
                          fontFamily: 'SpaceGrotesk',
                          fontWeight: FontWeight.w500,
                          fontSize: 15,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    _ChampSaisie(
                      controller: _nomController,
                      hint: "Jean Dupont",
                      obscure: false,
                    ),
                    // Email
                    const Padding(
                      padding: EdgeInsets.only(left: 8, bottom: 4, top: 12),
                      child: Text(
                        "Email",
                        style: TextStyle(
                          fontFamily: 'SpaceGrotesk',
                          fontWeight: FontWeight.w500,
                          fontSize: 15,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    _ChampSaisie(
                      controller: _emailController,
                      hint: "nom@exemple.com",
                      obscure: false,
                    ),
                    // Mot de passe
                    const Padding(
                      padding: EdgeInsets.only(left: 8, bottom: 4, top: 12),
                      child: Text(
                        "Mot de passe",
                        style: TextStyle(
                          fontFamily: 'SpaceGrotesk',
                          fontWeight: FontWeight.w500,
                          fontSize: 15,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    _ChampSaisie(
                      controller: _motDePasseController,
                      hint: "••••••••",
                      obscure: _obscure,
                      suffix: IconButton(
                        icon: Icon(
                          _obscure ? Icons.visibility_off : Icons.visibility,
                          color: const Color(0xFF90a4cb),
                        ),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                  ],
                ),
              ),
              // Primary Action
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                child: Consumer<AuthProvider>(
                  builder: (context, authProvider, child) {
                    if (authProvider.chargement) {
                      return Container(
                        width: double.infinity,
                        height: 56,
                        decoration: BoxDecoration(
                          color: const Color(0xFF0d59f2),
                          borderRadius: BorderRadius.circular(32),
                        ),
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: Colors.white,
                          ),
                        ),
                      );
                    }

                    return Column(
                      children: [
                        if (authProvider.erreur != null)
                          Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.red.withOpacity(0.3),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.error_outline,
                                  color: Colors.red,
                                  size: 20,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    authProvider.erreur!,
                                    style: const TextStyle(
                                      color: Colors.red,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0d59f2),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 18),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(32),
                              ),
                              elevation: 4,
                              textStyle: const TextStyle(
                                fontFamily: 'SpaceGrotesk',
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                            onPressed: () async {
                              final nomComplet = _nomController.text.trim();
                              final email = _emailController.text.trim();
                              final motDePasse = _motDePasseController.text;

                              if (nomComplet.isEmpty || email.isEmpty || motDePasse.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Veuillez remplir tous les champs'),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                                return;
                              }

                              // Diviser le nom complet en prénom et nom
                              final parts = nomComplet.split(' ');
                              final prenom = parts.isNotEmpty ? parts.first : nomComplet;
                              final nom = parts.length > 1 ? parts.sublist(1).join(' ') : nomComplet;

                              final succes = await authProvider.inscription(
                                nom: nom,
                                prenom: prenom,
                                email: email,
                                motDePasse: motDePasse,
                              );

                              if (succes && context.mounted) {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => const SuccesInscriptionPage(),
                                  ),
                                );
                              }
                            },
                            child: const Text("S'inscrire"),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              // Divider
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 1,
                        color: const Color(0xFF314368),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        "OU CONTINUER AVEC",
                        style: TextStyle(
                          fontFamily: 'SpaceGrotesk',
                          fontWeight: FontWeight.w500,
                          fontSize: 12,
                          color: Color(0xFF90a4cb),
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        height: 1,
                        color: const Color(0xFF314368),
                      ),
                    ),
                  ],
                ),
              ),
              // Social Sign-up
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _SocialIcon(
                      icon: Icons.apple,
                      onTap: () {},
                    ),
                    const SizedBox(width: 24),
                    _SocialIcon(
                      icon: Icons.g_mobiledata,
                      onTap: () {},
                    ),
                  ],
                ),
              ),
              // Footer Navigation
              Padding(
                padding: const EdgeInsets.only(bottom: 16, top: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Déjà un compte ? ",
                      style: TextStyle(
                        fontFamily: 'SpaceGrotesk',
                        fontSize: 15,
                        color: Color(0xFF90a4cb),
                      ),
                    ),
                    _HoverLink(
                      text: "Se connecter",
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const ConnexionPage(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              // Home Indicator (iOS Style)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Center(
                  child: Container(
                    width: 64,
                    height: 6,
                    decoration: BoxDecoration(
                      color: const Color(0xFF314368),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChampSaisie extends StatelessWidget {
  final TextEditingController? controller;
  final String hint;
  final bool obscure;
  final Widget? suffix;
  const _ChampSaisie({
    this.controller,
    required this.hint,
    this.obscure = false,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: const TextStyle(
        fontFamily: 'SpaceGrotesk',
        color: Colors.white,
        fontSize: 16,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          fontFamily: 'SpaceGrotesk',
          color: Color(0xFF90a4cb),
        ),
        filled: true,
        fillColor: const Color(0xFF182234),
        contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 0),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(32),
          borderSide: const BorderSide(color: Color(0xFF314368)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(32),
          borderSide: const BorderSide(color: Color(0xFF314368)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(32),
          borderSide: const BorderSide(color: Color(0xFF0d59f2), width: 2),
        ),
        suffixIcon: suffix,
      ),
    );
  }
}

class _SocialIcon extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _SocialIcon({required this.icon, required this.onTap});

  @override
  State<_SocialIcon> createState() => _SocialIconState();
}

class _SocialIconState extends State<_SocialIcon> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(28),
          splashColor: const Color(0xFF0d59f2).withOpacity(0.2),
          highlightColor: const Color(0xFF0d59f2).withOpacity(0.1),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: _hovering ? const Color(0xFF22304a) : const Color(0xFF182234),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: _hovering ? const Color(0xFF0d59f2) : const Color(0xFF314368),
                width: _hovering ? 2 : 1,
              ),
              boxShadow: _hovering
                  ? [
                      BoxShadow(
                        color: const Color(0xFF0d59f2).withOpacity(0.15),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : [],
            ),
            child: Center(
              child: Icon(
                widget.icon,
                color: Colors.white,
                size: 28,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HoverLink extends StatefulWidget {
  final String text;
  final VoidCallback onTap;
  const _HoverLink({required this.text, required this.onTap});

  @override
  State<_HoverLink> createState() => _HoverLinkState();
}

class _HoverLinkState extends State<_HoverLink> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 150),
          style: TextStyle(
            color: _hovering ? const Color(0xFF0d59f2).withOpacity(0.85) : const Color(0xFF0d59f2),
            fontWeight: FontWeight.bold,
            fontFamily: 'SpaceGrotesk',
            fontSize: 15,
            decoration: _hovering ? TextDecoration.underline : TextDecoration.none,
            decorationThickness: 2,
            decorationColor: const Color(0xFF0d59f2),
          ),
          child: Text(widget.text),
        ),
      ),
    );
  }
}
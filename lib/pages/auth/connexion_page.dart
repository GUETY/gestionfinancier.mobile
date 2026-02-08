import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../themes/couleurs.dart';
import '../../widgets/bouton_principal.dart';
import '../../providers/auth_provider.dart';
import 'mot_de_passe_oublie_page.dart';
import '../../pages/dashboard/dashboard_page.dart';
import 'inscription_page.dart';
class ConnexionPage extends StatefulWidget {
  const ConnexionPage({super.key});

  @override
  State<ConnexionPage> createState() => _ConnexionPageState();
}

class _ConnexionPageState extends State<ConnexionPage> {
  bool _motDePasseVisible = false;
  final _emailController = TextEditingController();
  final _motDePasseController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _motDePasseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppCouleurs.charbon,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: DefaultTextStyle(
            style: const TextStyle(fontFamily: 'PlusJakartaSans'),
            child: Column(
            children: [
              const SizedBox(height: 40),
              // Logo avec icône analytics
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppCouleurs.primaire.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Center(
                  child: Icon(
                    Icons.analytics_outlined,
                    color: AppCouleurs.primaire,
                    size: 36,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              // Titre
              const Text(
                'Connectez-vous',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Gérez vos finances en toute simplicité',
                style: TextStyle(
                  color: AppCouleurs.texteSecondaire,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 40),
              // Boutons de connexion sociale
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _BoutonSocial(
                    icone: Icons.g_mobiledata,
                    onPressed: () async {
                      final authProvider = Provider.of<AuthProvider>(context, listen: false);
                      final succes = await authProvider.connexionAvecGoogle();
                      
                      if (succes && context.mounted) {
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(
                            builder: (context) => const DashboardPage(),
                          ),
                          (route) => false,
                        );
                      } else if (authProvider.erreur != null && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(authProvider.erreur!),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                  ),
                  const SizedBox(width: 24),
                  _BoutonSocial(
                    icone: Icons.apple,
                    onPressed: () {},
                  ),
                  const SizedBox(width: 24),
                  _BoutonSocial(
                    icone: Icons.facebook,
                    onPressed: () {},
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // Séparateur
              Row(
                children: [
                  Expanded(
                    child: Divider(
                      color: Colors.white.withOpacity(0.05),
                      thickness: 1,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'OU CONTINUER AVEC',
                      style: TextStyle(
                        color: AppCouleurs.texteSecondaire.withOpacity(0.6),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Divider(
                      color: Colors.white.withOpacity(0.05),
                      thickness: 1,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // Champ Email
              _ChampSaisie(
                controller: _emailController,
                icone: Icons.mail_outline,
                placeholder: 'Email',
                typeClavier: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              // Champ Mot de passe
              _ChampSaisie(
                controller: _motDePasseController,
                icone: Icons.lock_outline,
                placeholder: 'Mot de passe',
                estMotDePasse: true,
                motDePasseVisible: _motDePasseVisible,
                onToggleVisibilite: () {
                  setState(() {
                    _motDePasseVisible = !_motDePasseVisible;
                  });
                },
              ),
              const SizedBox(height: 16),
              // Liens
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const MotDePasseOubliePage(),
                        ),
                      );
                    },
                    child: const Text(
                      'Mot de passe oublié ?',
                      style: TextStyle(
                        color: AppCouleurs.primaire,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        PageRouteBuilder(
                          pageBuilder: (context, animation, secondaryAnimation) => const InscriptionPage(),
                          transitionsBuilder: (context, animation, secondaryAnimation, child) {
                            return FadeTransition(
                              opacity: animation,
                              child: child,
                            );
                          },
                          transitionDuration: const Duration(milliseconds: 350),
                        ),
                      );
                    },
                    child: Text(
                      'Créer un compte',
                      style: TextStyle(
                        color: AppCouleurs.texteSecondaire,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // Bouton de connexion
              Consumer<AuthProvider>(
                builder: (context, authProvider, child) {
                  if (authProvider.chargement) {
                    return Container(
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppCouleurs.primaire,
                        borderRadius: BorderRadius.circular(16),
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
                      BoutonPrincipal(
                        texte: 'Se connecter',
                        icone: Icons.arrow_forward,
                        onPressed: () async {
                          final email = _emailController.text.trim();
                          final motDePasse = _motDePasseController.text;

                          if (email.isEmpty || motDePasse.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Veuillez remplir tous les champs'),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }

                          final succes = await authProvider.connexion(
                            email: email,
                            motDePasse: motDePasse,
                          );

                          if (succes && context.mounted) {
                            Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(
                                builder: (context) => const DashboardPage(),
                              ),
                              (route) => false,
                            );
                          }
                        },
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 32),
              // Conditions d'utilisation
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: TextStyle(
                    color: AppCouleurs.texteSecondaire.withOpacity(0.6),
                    fontSize: 11,
                    letterSpacing: 1.5,
                  ),
                  children: const [
                    TextSpan(text: 'EN CONTINUANT, VOUS ACCEPTEZ NOS\n'),
                    TextSpan(
                      text: 'CONDITIONS D\'UTILISATION',
                      style: TextStyle(
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
          ),
        ),
      ),
    );
  }
}

// Widget pour les boutons de connexion sociale
class _BoutonSocial extends StatelessWidget {
  final IconData icone;
  final VoidCallback onPressed;

  const _BoutonSocial({
    required this.icone,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(28),
          child: Center(
            child: Icon(
              icone,
              color: Colors.white,
              size: 28,
            ),
          ),
        ),
      ),
    );
  }
}

// Widget pour les champs de saisie
class _ChampSaisie extends StatelessWidget {
  final TextEditingController controller;
  final IconData icone;
  final String placeholder;
  final bool estMotDePasse;
  final bool motDePasseVisible;
  final VoidCallback? onToggleVisibilite;
  final TextInputType? typeClavier;

  const _ChampSaisie({
    required this.controller,
    required this.icone,
    required this.placeholder,
    this.estMotDePasse = false,
    this.motDePasseVisible = false,
    this.onToggleVisibilite,
    this.typeClavier,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: AppCouleurs.fondSombre,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: TextField(
        controller: controller,
        obscureText: estMotDePasse && !motDePasseVisible,
        keyboardType: typeClavier,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: placeholder,
          hintStyle: TextStyle(
            color: AppCouleurs.texteSecondaire,
          ),
          prefixIcon: Icon(
            icone,
            color: AppCouleurs.texteSecondaire,
            size: 20,
          ),
          suffixIcon: estMotDePasse
              ? IconButton(
                  icon: Icon(
                    motDePasseVisible
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: AppCouleurs.texteSecondaire,
                    size: 20,
                  ),
                  onPressed: onToggleVisibilite,
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }
}

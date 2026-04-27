import 'package:flutter/material.dart';
import '../themes/couleurs.dart';

class BoutonPrincipal extends StatelessWidget {
  final String texte;
  final IconData icone;
  final VoidCallback onPressed;

  const BoutonPrincipal({
    super.key,
    required this.texte,
    required this.icone,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppCouleurs.primaire,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(56),
        shape: const StadiumBorder(),
        shadowColor: AppCouleurs.primaire.withValues(alpha: 0.4),
        elevation: 8,
        textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
      ),
      onPressed: onPressed,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(texte),
          const SizedBox(width: 8),
          Icon(icone),
        ],
      ),
    );
  }
}


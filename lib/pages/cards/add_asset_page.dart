import 'package:flutter/material.dart';
import 'add_card_page.dart';

class AddAssetPage extends StatelessWidget {
  const AddAssetPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF101622).withValues(alpha:0.85),
        ),
        child: Stack(
          children: [
            // Blur effect backdrop
            Positioned.fill(
              child: GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  color: Colors.transparent,
                ),
              ),
            ),
            
            // Content
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 40),
                  
                  // Header
                  const Column(
                    children: [
                      Text(
                        'Ajouter un actif',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: -0.5,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Choisissez comment importer vos fonds',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF94a3b8),
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 40),
                  
                  // Options
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        _AddAssetOption(
                          icon: Icons.credit_card,
                          iconColor: const Color(0xFF3b82f6),
                          glowColor: const Color(0xFF3b82f6).withValues(alpha:0.3),
                          title: 'Ajouter une Carte',
                          subtitle: 'Débit, Crédit ou Virtuelle',
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => const AddCardPage(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 24),
                        _AddAssetOption(
                          icon: Icons.account_balance,
                          iconColor: const Color(0xFFa855f7),
                          glowColor: const Color(0xFFa855f7).withValues(alpha:0.3),
                          title: 'Lier une Banque',
                          subtitle: 'Synchronisation sécurisée',
                          onTap: () {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Fonction "Lier une banque" à venir'),
                                backgroundColor: Color(0xFF0d59f2),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 24),
                        _AddAssetOption(
                          icon: Icons.account_balance_wallet,
                          iconColor: const Color(0xFF10b981),
                          glowColor: const Color(0xFF10b981).withValues(alpha:0.3),
                          title: 'Saisie Manuelle',
                          subtitle: 'Espèces, Or ou Crypto',
                          onTap: () {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Fonction "Saisie manuelle" à venir'),
                                backgroundColor: Color(0xFF0d59f2),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 40),
                  
                  // Close button
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha:0.3),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Transform.rotate(
                        angle: 0.785398, // 45 degrees in radians
                        child: const Icon(
                          Icons.add,
                          color: Color(0xFF0f172a),
                          size: 32,
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddAssetOption extends StatefulWidget {
  final IconData icon;
  final Color iconColor;
  final Color glowColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _AddAssetOption({
    required this.icon,
    required this.iconColor,
    required this.glowColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  State<_AddAssetOption> createState() => _AddAssetOptionState();
}

class _AddAssetOptionState extends State<_AddAssetOption> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1e293b).withValues(alpha:0.4),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withValues(alpha:0.05),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: widget.iconColor.withValues(alpha:0.1),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: widget.glowColor,
                      blurRadius: 20,
                      spreadRadius: 0,
                    ),
                  ],
                ),
                child: Icon(
                  widget.icon,
                  color: widget.iconColor,
                  size: 32,
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.subtitle,
                      style: const TextStyle(
                        color: Color(0xFF64748b),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}



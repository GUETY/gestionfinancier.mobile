import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'add_asset_page.dart';
import 'all_accounts_page.dart';
import 'package:gestion_financier_mobile/providers/carte_provider.dart';
import 'package:gestion_financier_mobile/pages/stats/stats_page.dart';
import 'package:gestion_financier_mobile/pages/profile/profile_page.dart';

class CardsPage extends StatefulWidget {
  const CardsPage({super.key});

  @override
  State<CardsPage> createState() => _CardsPageState();
}

class _CardsPageState extends State<CardsPage> {
  @override
  void initState() {
    super.initState();
    // Charger les cartes au démarrage
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CarteProvider>().chargerCartes();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101622),
      body: SafeArea(
        child: Consumer<CarteProvider>(
          builder: (context, carteProvider, child) {
            return Stack(
              children: [
                SingleChildScrollView(
                  child: Column(
                    children: [
                      // Header
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: const Color(0xFF1e293b),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFF334155),
                                  width: 1,
                                ),
                              ),
                              child: IconButton(
                                icon: const Icon(
                                  Icons.arrow_back,
                                  color: Colors.white,
                                  size: 20,
                                ),
                                onPressed: () {
                                  Navigator.of(context).pop();
                                },
                              ),
                            ),
                            const SizedBox(width: 16),
                            const Text(
                              'Mes cartes',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Cards Carousel
                      if (carteProvider.cartes.isNotEmpty)
                        _buildCardsCarousel(carteProvider.cartes)
                      else
                        const Padding(
                          padding: EdgeInsets.all(32),
                          child: Text(
                            'Aucune carte trouvée. Ajoutez votre première carte.',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 16,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),

                      const SizedBox(height: 32),

                      // Quick Actions
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Actions rapides',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _QuickActionButton(
                                  icon: Icons.add_card,
                                  label: 'Ajouter\nune carte',
                                  onTap: () {
                                    final carteProvider = context.read<CarteProvider>();
                                    Navigator.of(context).push(
                                      PageRouteBuilder(
                                        opaque: false,
                                        barrierColor: Colors.black.withValues(alpha: 0.5),
                                        pageBuilder: (context, animation, secondaryAnimation) {
                                          return FadeTransition(
                                            opacity: animation,
                                            child: const AddAssetPage(),
                                          );
                                        },
                                        transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                          return SlideTransition(
                                            position: Tween<Offset>(
                                              begin: const Offset(0, 1),
                                              end: Offset.zero,
                                            ).animate(CurvedAnimation(
                                              parent: animation,
                                              curve: Curves.easeOutCubic,
                                            )),
                                            child: child,
                                          );
                                        },
                                        transitionDuration: const Duration(milliseconds: 400),
                                      ),
                                    ).then((_) {
                                      // Rafraîchir les cartes après ajout (provider capturé avant l'appel)
                                      carteProvider.chargerCartes();
                                    });
                                  },
                                ),
                                _QuickActionButton(
                                  icon: Icons.account_balance_wallet,
                                  label: 'Tous les\ncomptes',
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (context) => const AllAccountsPage(),
                                      ),
                                    );
                                  },
                                ),
                                _QuickActionButton(
                                  icon: Icons.bar_chart,
                                  label: 'Statistiques',
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (context) => const StatsPage(),
                                      ),
                                    );
                                  },
                                ),
                                _QuickActionButton(
                                  icon: Icons.settings,
                                  label: 'Paramètres',
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (context) => const ProfilePage(),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 32),

                      // Recent Transactions or Account Cards
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Comptes récents',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            if (carteProvider.cartes.isNotEmpty)
                              ...carteProvider.cartes.take(3).map((carte) {
                                final Map<String, dynamic> m = carte as Map<String, dynamic>;
                                final String title = (m['nom'] as String?) ?? 'Carte';
                                final String rawNumber = (m['numero'] as String?) ?? '';
                                final String subtitle = (rawNumber.isNotEmpty
                                  ? rawNumber.replaceAllMapped(RegExp(r'.{4}'), (match) => '${match.group(0)} ').trim()
                                  : '**** **** **** ****');
                                final String amount = '${((m['solde'] as num?)?.toDouble() ?? 0.0).toStringAsFixed(2)} €';

                                return _AccountCardWidget(
                                  icon: Icons.credit_card,
                                  iconColor: const Color(0xFF0d59f2),
                                  title: title,
                                  subtitle: subtitle,
                                  rawNumber: rawNumber,
                                  amount: amount,
                                  change: null,
                                  progress: null,
                                );
                              })
                            else
                              const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(32),
                                  child: Text(
                                    'Aucun compte trouvé',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 100),
                    ],
                  ),
                ),

                // Floating Action Button
                Positioned(
                  bottom: 96,
                  right: 24,
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0d59f2),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF0d59f2).withValues(alpha: 0.4),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: const Icon(
                        Icons.add,
                        color: Colors.white,
                        size: 32,
                      ),
                      onPressed: () {
                        Navigator.of(context).push(
                          PageRouteBuilder(
                            opaque: false,
                            barrierColor: Colors.black.withValues(alpha: 0.5),
                            pageBuilder: (context, animation, secondaryAnimation) {
                              return FadeTransition(
                                opacity: animation,
                                child: const AddAssetPage(),
                              );
                            },
                            transitionsBuilder: (context, animation, secondaryAnimation, child) {
                              return SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(0, 1),
                                  end: Offset.zero,
                                ).animate(CurvedAnimation(
                                  parent: animation,
                                  curve: Curves.easeOutCubic,
                                )),
                                child: child,
                              );
                            },
                            transitionDuration: const Duration(milliseconds: 400),
                          ),
                        ).then((_) {
                          // Rafraîchir les cartes après ajout (provider capturé avant l'appel)
                          carteProvider.chargerCartes();
                        });
                      },
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildCardsCarousel(List<dynamic> cartes) {
    return SizedBox(
      height: 220,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: cartes.length,
        itemBuilder: (context, index) {
          final carte = cartes[index];
          final Map<String, dynamic> m = carte as Map<String, dynamic>;
          return Container(
            width: 320,
            margin: const EdgeInsets.only(right: 16),
              child: _CardWidget(
              gradient: const LinearGradient(
                colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              balance: '${((m['solde'] as num?)?.toDouble() ?? 0.0).toStringAsFixed(2)} €',
              cardNumber: (m['numero'] as String?) ?? '**** **** **** ****',
              holderName: (m['nom'] as String?) ?? 'Titulaire',
              expiry: (m['dateExpiration'] as String?) ?? (m['expiration'] as String?) ?? 'MM/YY',
              cardType: (m['type'] as String?) ?? 'Carte',
              isMastercard: ((m['type'] as String?)?.toLowerCase() ?? '') == 'mastercard',
            ),
          );
        },
      ),
    );
  }
}

// Widget pour les cartes bancaires
class _CardWidget extends StatefulWidget {
  final Gradient gradient;
  final String balance;
  final String cardNumber;
  final String holderName;
  final String expiry;
  final String cardType;
  final bool isMastercard;

  const _CardWidget({
    required this.gradient,
    required this.balance,
    required this.cardNumber,
    required this.holderName,
    required this.expiry,
    required this.cardType,
    this.isMastercard = false,
  });

  @override
  State<_CardWidget> createState() => _CardWidgetState();
}

class _CardWidgetState extends State<_CardWidget> {
  bool _masked = true;

  String _formattedNumber(String num) {
    final cleaned = num.replaceAll(RegExp(r'\s+'), '');
    if (cleaned.length <= 4) return cleaned;
    final groups = <String>[];
    for (var i = 0; i < cleaned.length; i += 4) {
      groups.add(cleaned.substring(i, (i + 4).clamp(0, cleaned.length)));
    }
    return groups.join(' ');
  }

  String _maskedNumber(String num) {
    final cleaned = num.replaceAll(RegExp(r'\s+'), '');
    if (cleaned.length <= 4) return '****';
    final last4 = cleaned.substring(cleaned.length - 4);
    final maskedGroups = List.filled((cleaned.length - 4) ~/ 4 + ((cleaned.length - 4) % 4 == 0 ? 0 : 1), '****', growable: true);
    maskedGroups.add(last4);
    return maskedGroups.join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final displayNumber = _masked ? _maskedNumber(widget.cardNumber) : _formattedNumber(widget.cardNumber);

    return Container(
      width: 320,
      height: 200,
      decoration: BoxDecoration(
        gradient: widget.gradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Card Content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row: card type + eye button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.cardType,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.holderName,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        if (widget.isMastercard)
                          Container(
                            width: 36,
                            height: 20,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.all(Radius.circular(4)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(width: 10, height: 10, decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle)),
                                const SizedBox(width: 4),
                                Container(width: 10, height: 10, decoration: const BoxDecoration(color: Colors.orange, shape: BoxShape.circle)),
                              ],
                            ),
                          ),
                        const SizedBox(width: 8),
                        IconButton(
                          onPressed: () => setState(() => _masked = !_masked),
                          icon: Icon(_masked ? Icons.visibility_off : Icons.visibility, color: Colors.white),
                        ),
                      ],
                    ),
                  ],
                ),
                const Spacer(),
                // Card Number
                Text(
                  displayNumber,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 12),
                // Expiry and Balance
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'EXP',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          widget.expiry,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text(
                          'SOLDE',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          widget.balance,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Widget pour les actions rapides
class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: const Color(0xFF1e293b),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFF334155),
                width: 1,
              ),
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// Widget pour les cartes de compte
class _AccountCardWidget extends StatefulWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String rawNumber;
  final String amount;
  final String? change;
  final double? progress;

  const _AccountCardWidget({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.rawNumber,
    required this.amount,
    this.change,
    this.progress,
  });

  @override
  State<_AccountCardWidget> createState() => _AccountCardWidgetState();
}

class _AccountCardWidgetState extends State<_AccountCardWidget> {
  bool _masked = true;

  String _formattedNumber(String num) {
    final cleaned = num.replaceAll(RegExp(r'\s+'), '');
    if (cleaned.isEmpty) return widget.subtitle;
    final groups = <String>[];
    for (var i = 0; i < cleaned.length; i += 4) {
      groups.add(cleaned.substring(i, (i + 4).clamp(0, cleaned.length)));
    }
    return groups.join(' ');
  }

  String _maskedNumber(String num) {
    final cleaned = num.replaceAll(RegExp(r'\s+'), '');
    if (cleaned.isEmpty) return widget.subtitle;
    if (cleaned.length <= 4) return '****';
    final last4 = cleaned.substring(cleaned.length - 4);
    final maskedCount = ((cleaned.length - 4) / 4).ceil();
    final parts = List.filled(maskedCount, '****', growable: true);
    parts.add(last4);
    return parts.join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final display = widget.rawNumber.isNotEmpty
        ? (_masked ? _maskedNumber(widget.rawNumber) : _formattedNumber(widget.rawNumber))
        : widget.subtitle;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1e293b),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF334155),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: widget.iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              widget.icon,
              color: widget.iconColor,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  display,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: () => setState(() => _masked = !_masked),
            icon: Icon(_masked ? Icons.visibility_off : Icons.visibility, color: Colors.white70, size: 20),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                widget.amount,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (widget.change != null) ...[
                const SizedBox(height: 4),
                Text(
                  widget.change!,
                  style: const TextStyle(
                    color: Color(0xFF10b981),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}



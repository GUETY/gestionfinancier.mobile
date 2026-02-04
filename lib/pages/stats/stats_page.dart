import 'package:flutter/material.dart';
import 'package:gestion_financier_mobile/pages/stats/category_ranking_page.dart';
import 'dart:math' as math;

class StatsPage extends StatefulWidget {
  const StatsPage({super.key});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> with TickerProviderStateMixin {
  String _period = 'Mois';
  late AnimationController _barController;
  late AnimationController _donutController;
  late AnimationController _transitionController;
  int? _selectedBarIndex;

  // Données pour chaque période
  final Map<String, Map<String, dynamic>> _periodData = {
    'Semaine': {
      'labels': ['LUN', 'MAR', 'MER', 'JEU', 'VEN', 'SAM', 'DIM'],
      'revenus': [0.6, 0.7, 0.9, 0.8, 0.85, 0.4, 0.3],
      'depenses': [0.5, 0.6, 0.4, 0.7, 0.55, 0.8, 0.6],
      'total': '+420.50 €',
      'trend': '+8.2%',
      'comparison': 'vs semaine dernière',
    },
    'Mois': {
      'labels': ['SEM 01', 'SEM 02', 'SEM 03', 'SEM 04'],
      'revenus': [0.7, 0.9, 0.6, 0.85],
      'depenses': [0.5, 0.4, 0.95, 0.55],
      'total': '+1,420.50 €',
      'trend': '+12.4%',
      'comparison': 'vs mois dernier',
    },
    'Année': {
      'labels': ['T1', 'T2', 'T3', 'T4'],
      'revenus': [0.65, 0.85, 0.75, 0.9],
      'depenses': [0.7, 0.6, 0.8, 0.5],
      'total': '+8,540.00 €',
      'trend': '+15.8%',
      'comparison': 'vs année dernière',
    },
  };

  @override
  void initState() {
    super.initState();
    _barController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
    _donutController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();
    _transitionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
  }

  @override
  void dispose() {
    _barController.dispose();
    _donutController.dispose();
    _transitionController.dispose();
    super.dispose();
  }

  void _changePeriod(String newPeriod) {
    if (_period == newPeriod) return;
    
    setState(() {
      _selectedBarIndex = null;
    });
    
    _transitionController.forward(from: 0).then((_) {
      setState(() {
        _period = newPeriod;
      });
      _barController.forward(from: 0);
      _donutController.forward(from: 0);
      _transitionController.reverse();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101622),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Navigation Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 8, 0, 0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const Expanded(
                      child: Text(
                        'Statistiques Détaillées',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Space Grotesk',
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.share, color: Colors.white),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
              // Period Selector
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _PeriodButton(
                      label: 'Semaine',
                      selected: _period == 'Semaine',
                      onTap: () => _changePeriod('Semaine'),
                    ),
                    _PeriodButton(
                      label: 'Mois',
                      selected: _period == 'Mois',
                      onTap: () => _changePeriod('Mois'),
                    ),
                    _PeriodButton(
                      label: 'Année',
                      selected: _period == 'Année',
                      onTap: () => _changePeriod('Année'),
                    ),
                  ],
                ),
              ),
              // Revenus vs Dépenses
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Revenus vs Dépenses',
                          style: TextStyle(
                            color: Color(0xFF90a4cb),
                            fontFamily: 'Space Grotesk',
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          child: Text(
                            _periodData[_period]!['total'] as String,
                            key: ValueKey(_period),
                            style: const TextStyle(
                              fontFamily: 'Space Grotesk',
                              fontWeight: FontWeight.bold,
                              fontSize: 28,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          child: Row(
                            key: ValueKey('trend_$_period'),
                            children: [
                              const Icon(Icons.trending_up, color: Color(0xFF0bda5e), size: 16),
                              const SizedBox(width: 4),
                              Text(
                                '${_periodData[_period]!['trend']} ${_periodData[_period]!['comparison']}',
                                style: const TextStyle(
                                  color: Color(0xFF0bda5e),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  fontFamily: 'Space Grotesk',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        _LegendDot(color: const Color(0xFF0d59f2), label: 'Revenu'),
                        const SizedBox(width: 12),
                        _LegendDot(color: Color(0xFFA855F7), label: 'Dépense'),
                      ],
                    ),
                  ],
                ),
              ),
              // Bar Chart
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: SizedBox(
                  height: 180,
                  child: AnimatedBuilder(
                    animation: Listenable.merge([_barController, _transitionController]),
                    builder: (context, child) {
                      final data = _periodData[_period]!;
                      final labels = data['labels'] as List<String>;
                      final revenus = data['revenus'] as List<double>;
                      final depenses = data['depenses'] as List<double>;
                      final opacity = 1.0 - _transitionController.value;
                      
                      return Opacity(
                        opacity: opacity,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: List.generate(labels.length, (i) {
                            final revenu = revenus[i] * _barController.value;
                            final depense = depenses[i] * _barController.value;
                            final isSelected = _selectedBarIndex == i;
                            
                            return Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedBarIndex = isSelected ? null : i;
                                  });
                                },
                                child: MouseRegion(
                                  cursor: SystemMouseCursors.click,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Expanded(
                                        child: Row(
                                          crossAxisAlignment: CrossAxisAlignment.end,
                                          children: [
                                            Expanded(
                                              child: AnimatedContainer(
                                                duration: const Duration(milliseconds: 300),
                                                curve: Curves.easeOutCubic,
                                                margin: const EdgeInsets.symmetric(horizontal: 2),
                                                height: 120 * revenu,
                                                decoration: BoxDecoration(
                                                  gradient: LinearGradient(
                                                    colors: isSelected
                                                        ? [const Color(0xFF0d59f2), const Color(0xFF0d59f2)]
                                                        : [const Color(0xFF0d59f2), const Color(0x330d59f2)],
                                                    begin: Alignment.topCenter,
                                                    end: Alignment.bottomCenter,
                                                  ),
                                                  borderRadius: BorderRadius.circular(6),
                                                  boxShadow: isSelected
                                                      ? [
                                                          BoxShadow(
                                                            color: const Color(0xFF0d59f2).withOpacity(0.5),
                                                            blurRadius: 12,
                                                            spreadRadius: 2,
                                                          )
                                                        ]
                                                      : [],
                                                ),
                                              ),
                                            ),
                                            Expanded(
                                              child: AnimatedContainer(
                                                duration: const Duration(milliseconds: 300),
                                                curve: Curves.easeOutCubic,
                                                margin: const EdgeInsets.symmetric(horizontal: 2),
                                                height: 120 * depense,
                                                decoration: BoxDecoration(
                                                  gradient: LinearGradient(
                                                    colors: isSelected
                                                        ? [const Color(0xFFA855F7), const Color(0xFFA855F7)]
                                                        : [const Color(0xFFA855F7), const Color(0x33A855F7)],
                                                    begin: Alignment.topCenter,
                                                    end: Alignment.bottomCenter,
                                                  ),
                                                  borderRadius: BorderRadius.circular(6),
                                                  boxShadow: isSelected
                                                      ? [
                                                          BoxShadow(
                                                            color: const Color(0xFFA855F7).withOpacity(0.5),
                                                            blurRadius: 12,
                                                            spreadRadius: 2,
                                                          )
                                                        ]
                                                      : [],
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        labels[i],
                                        style: TextStyle(
                                          color: isSelected
                                              ? Colors.white
                                              : const Color(0xFF90a4cb),
                                          fontWeight: isSelected
                                              ? FontWeight.bold
                                              : FontWeight.bold,
                                          fontSize: isSelected ? 12 : 11,
                                          fontFamily: 'Space Grotesk',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      );
                    },
                  ),
                ),
              ),
              // Donut Chart
              Padding(
                padding: const EdgeInsets.only(top: 16, left: 0, right: 0),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF181F2F),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(40),
                      topRight: Radius.circular(40),
                    ),
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 24),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 24),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Répartition des dépenses',
                            style: TextStyle(
                              fontFamily: 'Space Grotesk',
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const SizedBox(width: 16),
                          AnimatedBuilder(
                            animation: _donutController,
                            builder: (context, child) {
                              return CustomPaint(
                                painter: _DonutChartPainter(_donutController.value),
                                size: const Size(120, 120),
                              );
                            },
                          ),
                          const SizedBox(width: 24),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                _DonutLegend(color: Color(0xFF0d59f2), label: 'Logement', percent: 45),
                                SizedBox(height: 8),
                                _DonutLegend(color: Color(0xFFA855F7), label: 'Alimentation', percent: 25),
                                SizedBox(height: 8),
                                _DonutLegend(color: Color(0xFF10b981), label: 'Loisirs', percent: 15),
                                SizedBox(height: 8),
                                _DonutLegend(color: Color(0xFFF59E0B), label: 'Autres', percent: 15),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                        ],
                      ),
                      const SizedBox(height: 24),
                      // Top Catégories
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Top Catégories',
                              style: TextStyle(
                                fontFamily: 'Space Grotesk',
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: Color(0xFF90a4cb),
                                letterSpacing: 1.2,
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => const CategoryRankingPage(),
                                  ),
                                );
                              },
                              child: const Text(
                                'Voir tout',
                                style: TextStyle(
                                  color: Color(0xFF0d59f2),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  fontFamily: 'Space Grotesk',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Catégories
                      const _CategoryCard(
                        icon: Icons.home,
                        color: Color(0xFF0d59f2),
                        title: 'Loyer & Charges',
                        subtitle: 'Logement • 3 transactions',
                        amount: '1,102.50 €',
                        trend: 'Stagnant',
                        trendColor: Color(0xFF90a4cb),
                      ),
                      SizedBox(height: 8),
                      _CategoryCard(
                        icon: Icons.restaurant,
                        color: Color(0xFFA855F7),
                        title: 'Restaurants & Bars',
                        subtitle: 'Alimentation • 12 transactions',
                        amount: '412.00 €',
                        trend: '+5.2% ↑',
                        trendColor: Color(0xFF10b981),
                      ),
                      SizedBox(height: 8),
                      _CategoryCard(
                        icon: Icons.shopping_bag,
                        color: Color(0xFF10b981),
                        title: 'Shopping & Mode',
                        subtitle: 'Loisirs • 5 transactions',
                        amount: '245.80 €',
                        trend: '-12.8% ↓',
                        trendColor: Color(0xFFF43F5E),
                      ),
                      const SizedBox(height: 24),
                      // Insight
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF0d59f2), Color(0xFFA855F7)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF0d59f2).withOpacity(0.15),
                                blurRadius: 16,
                              ),
                            ],
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.lightbulb, color: Colors.white, size: 18),
                              ),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Insight Intelligent',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                        fontFamily: 'Space Grotesk',
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      "Vous avez dépensé 15% de moins en divertissement ce mois-ci. Cela vous a permis d'économiser 120€ supplémentaires.",
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                        fontFamily: 'Space Grotesk',
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],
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

class _PeriodButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _PeriodButton({required this.label, required this.selected, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          height: 40,
          decoration: BoxDecoration(
            color: selected ? Colors.white : const Color(0xFF1e2638),
            borderRadius: BorderRadius.circular(12),
            boxShadow: selected
                ? [BoxShadow(color: const Color(0xFF0d59f2).withOpacity(0.08), blurRadius: 8)]
                : [],
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: selected ? const Color(0xFF0d59f2) : const Color(0xFF90a4cb),
                fontWeight: FontWeight.bold,
                fontSize: 15,
                fontFamily: 'Space Grotesk',
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.6),
                blurRadius: 8,
              ),
            ],
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
            fontFamily: 'Space Grotesk',
          ),
        ),
      ],
    );
  }
}

class _DonutChartPainter extends CustomPainter {
  final double progress;
  _DonutChartPainter(this.progress);
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;
    final total = 100.0;
    final segments = [45.0, 25.0, 15.0, 15.0];
    final colors = [
      const Color(0xFF0d59f2),
      const Color(0xFFA855F7),
      const Color(0xFF10b981),
      const Color(0xFFF59E0B),
    ];
    double start = -math.pi / 2;
    for (int i = 0; i < segments.length; i++) {
      final sweep = 2 * math.pi * (segments[i] / total) * progress;
      final paint = Paint()
        ..color = colors[i]
        ..style = PaintingStyle.stroke
        ..strokeWidth = 13
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        sweep,
        false,
        paint,
      );
      start += 2 * math.pi * (segments[i] / total);
    }
    // Centre blanc
    final centerPaint = Paint()
      ..color = const Color(0xFF101622)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius - 13 / 2, centerPaint);
    // Texte au centre
    final textSpan = TextSpan(
      text: '2,450€',
      style: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.bold,
        fontSize: 20,
        fontFamily: 'Space Grotesk',
      ),
    );
    final tp = TextPainter(
      text: textSpan,
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );
    tp.layout();
    tp.paint(canvas, Offset(center.dx - tp.width / 2, center.dy - tp.height / 2));
  }
  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) => oldDelegate.progress != progress;
}

class _DonutLegend extends StatelessWidget {
  final Color color;
  final String label;
  final int percent;
  const _DonutLegend({required this.color, required this.label, required this.percent});
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 13,
            fontFamily: 'Space Grotesk',
          ),
        ),
        const Spacer(),
        Text(
          '$percent%',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 13,
            fontFamily: 'Space Grotesk',
          ),
        ),
      ],
    );
  }
}

class _CategoryCard extends StatefulWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String amount;
  final String trend;
  final Color trendColor;
  const _CategoryCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.trend,
    required this.trendColor,
  });
  @override
  State<_CategoryCard> createState() => _CategoryCardState();
}

class _CategoryCardState extends State<_CategoryCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _isHovered ? const Color(0xFF242d42) : const Color(0xFF1e2638),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: _isHovered ? widget.color.withOpacity(0.5) : Colors.white12,
            width: _isHovered ? 2 : 1,
          ),
          boxShadow: _isHovered
              ? [
                  BoxShadow(
                    color: widget.color.withOpacity(0.2),
                    blurRadius: 12,
                    spreadRadius: 1,
                  ),
                ]
              : [],
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: widget.color.withOpacity(_isHovered ? 0.2 : 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(widget.icon, color: widget.color, size: 28),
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
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      fontFamily: 'Space Grotesk',
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.subtitle,
                    style: const TextStyle(
                      color: Color(0xFF90a4cb),
                      fontSize: 12,
                      fontFamily: 'Space Grotesk',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  widget.amount,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: _isHovered ? 16 : 15,
                    fontFamily: 'Space Grotesk',
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.trend,
                  style: TextStyle(
                    color: widget.trendColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    fontFamily: 'Space Grotesk',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

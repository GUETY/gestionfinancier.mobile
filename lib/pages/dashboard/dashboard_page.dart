import 'package:flutter/material.dart';
import '../transactions/transactions_page.dart';
import '../profile/profile_page.dart';
import '../stats/stats_page.dart';
import '../notifications/notifications_page.dart';
import '../goals/savings_goals_page.dart';
import '../cards/cards_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> with TickerProviderStateMixin {
  bool _isAmountVisible = true;
  late AnimationController _eyeAnimationController;
  late Animation<double> _eyeAnimation;
  late AnimationController _chartAnimationController;
  late Animation<double> _chartAnimation;
  late AnimationController _transactionAnimationController;
  late List<Animation<double>> _transactionAnimations;
  int? _selectedDayIndex;

  @override
  void initState() {
    super.initState();
    _eyeAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _eyeAnimation = CurvedAnimation(
      parent: _eyeAnimationController,
      curve: Curves.easeInOut,
    );
    
    _chartAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _chartAnimation = CurvedAnimation(
      parent: _chartAnimationController,
      curve: Curves.easeInOutCubic,
    );
    _chartAnimationController.forward();

    // Animation pour les transactions
    _transactionAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    
    _transactionAnimations = List.generate(3, (index) {
      final start = index * 0.15;
      final end = start + 0.5;
      return CurvedAnimation(
        parent: _transactionAnimationController,
        curve: Interval(start, end, curve: Curves.easeOutCubic),
      );
    });
    
    _transactionAnimationController.forward();
  }

  @override
  void dispose() {
    _eyeAnimationController.dispose();
    _chartAnimationController.dispose();
    _transactionAnimationController.dispose();
    super.dispose();
  }

  void _toggleAmountVisibility() {
    setState(() {
      _isAmountVisible = !_isAmountVisible;
      if (_isAmountVisible) {
        _eyeAnimationController.reverse();
      } else {
        _eyeAnimationController.forward();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      body: SafeArea(
        child: Stack(
          children: [
            // Main content
            SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 180),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  // Header
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'BIENVENUE',
                              style: TextStyle(
                                fontFamily: 'Plus Jakarta Sans',
                                fontWeight: FontWeight.w500,
                                fontSize: 12,
                                color: Color(0xFF64748b),
                                letterSpacing: 2,
                                height: 1.5,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Jean Dupont',
                              style: TextStyle(
                                fontFamily: 'Plus Jakarta Sans',
                                fontWeight: FontWeight.bold,
                                fontSize: 26,
                                color: Colors.white,
                                height: 1.1,
                              ),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => const ProfilePage(),
                              ),
                            );
                          },
                          child: Stack(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFF334155), Color(0xFF0f172a)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  border: Border.all(color: Color(0xFF334155), width: 1),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.2),
                                      blurRadius: 12,
                                    ),
                                  ],
                                ),
                                child: const Center(
                                  child: Icon(Icons.person, color: Color(0xFF94a3b8), size: 28),
                                ),
                              ),
                              Positioned(
                                top: 4,
                                right: 4,
                                child: Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: Color(0xFF0ea5e9),
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Color(0xFF020617), width: 2),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Solde Card
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF111827),
                        borderRadius: BorderRadius.circular(40),
                        border: Border.all(color: Color(0xFF1e293b)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.25),
                            blurRadius: 24,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            right: -80,
                            top: -80,
                            child: Container(
                              width: 200,
                              height: 200,
                              decoration: BoxDecoration(
                                color: const Color(0xFF0ea5e9).withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(32),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Solde Total',
                                      style: TextStyle(
                                        fontFamily: 'Plus Jakarta Sans',
                                        fontWeight: FontWeight.w500,
                                        fontSize: 15,
                                        color: Color(0xFF94a3b8),
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: _toggleAmountVisibility,
                                      child: AnimatedBuilder(
                                        animation: _eyeAnimation,
                                        builder: (context, child) {
                                          return Icon(
                                            _isAmountVisible
                                                ? Icons.visibility
                                                : Icons.visibility_off,
                                            color: const Color(0xFF64748b),
                                            size: 22,
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 300),
                                  transitionBuilder: (child, animation) {
                                    return FadeTransition(
                                      opacity: animation,
                                      child: ScaleTransition(
                                        scale: animation,
                                        child: child,
                                      ),
                                    );
                                  },
                                  child: Row(
                                    key: ValueKey(_isAmountVisible),
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        _isAmountVisible ? '12 450,00' : '••••••',
                                        style: TextStyle(
                                          fontFamily: 'Plus Jakarta Sans',
                                          fontWeight: FontWeight.bold,
                                          fontSize: 38,
                                          color: Colors.white,
                                          letterSpacing: _isAmountVisible ? 0 : 4,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      const Padding(
                                        padding: EdgeInsets.only(bottom: 4),
                                        child: Text(
                                          '€',
                                          style: TextStyle(
                                            fontFamily: 'Plus Jakarta Sans',
                                            fontWeight: FontWeight.w500,
                                            fontSize: 22,
                                            color: Color(0xFF94a3b8),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 24),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Row(
                                            children: [
                                              Icon(Icons.arrow_upward, color: Color(0xFF34d399), size: 16),
                                              SizedBox(width: 4),
                                              Text(
                                                'REVENUS',
                                                style: TextStyle(
                                                  fontFamily: 'Plus Jakarta Sans',
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 10,
                                                  color: Color(0xFF34d399),
                                                  letterSpacing: 1.2,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                          AnimatedSwitcher(
                                            duration: const Duration(milliseconds: 300),
                                            transitionBuilder: (child, animation) {
                                              return FadeTransition(
                                                opacity: animation,
                                                child: ScaleTransition(
                                                  scale: animation,
                                                  child: child,
                                                ),
                                              );
                                            },
                                            child: Text(
                                              _isAmountVisible ? '+2 500€' : '••••',
                                              key: ValueKey(_isAmountVisible),
                                              style: TextStyle(
                                                fontFamily: 'Plus Jakarta Sans',
                                                fontWeight: FontWeight.w600,
                                                fontSize: 18,
                                                color: Colors.white,
                                                letterSpacing: _isAmountVisible ? 0 : 2,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Row(
                                            children: [
                                              Icon(Icons.arrow_downward, color: Color(0xFFf43f5e), size: 16),
                                              SizedBox(width: 4),
                                              Text(
                                                'DÉPENSES',
                                                style: TextStyle(
                                                  fontFamily: 'Plus Jakarta Sans',
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 10,
                                                  color: Color(0xFFf43f5e),
                                                  letterSpacing: 1.2,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                          AnimatedSwitcher(
                                            duration: const Duration(milliseconds: 300),
                                            transitionBuilder: (child, animation) {
                                              return FadeTransition(
                                                opacity: animation,
                                                child: ScaleTransition(
                                                  scale: animation,
                                                  child: child,
                                                ),
                                              );
                                            },
                                            child: Text(
                                              _isAmountVisible ? '-1 300€' : '••••',
                                              key: ValueKey(_isAmountVisible),
                                              style: TextStyle(
                                                fontFamily: 'Plus Jakarta Sans',
                                                fontWeight: FontWeight.w600,
                                                fontSize: 18,
                                                color: Colors.white,
                                                letterSpacing: _isAmountVisible ? 0 : 2,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Bouton Mes Cartes
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: InkWell(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (context) => const CardsPage()),
                        );
                      },
                      borderRadius: BorderRadius.circular(24),
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF2563eb), Color(0xFF0d59f2)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: const Color(0xFF3b82f6).withOpacity(0.3)),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF0d59f2).withOpacity(0.3),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(
                                Icons.credit_card,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 16),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Mes Cartes & Comptes',
                                    style: TextStyle(
                                      fontFamily: 'Plus Jakarta Sans',
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Gérez vos cartes et comptes liés',
                                    style: TextStyle(
                                      fontFamily: 'Plus Jakarta Sans',
                                      fontSize: 13,
                                      color: Color(0xFFe0e7ff),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.arrow_forward_ios,
                              color: Colors.white,
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Graphique des dépenses
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Graphique des dépenses',
                              style: TextStyle(
                                fontFamily: 'Plus Jakarta Sans',
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: Colors.white,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1e293b),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(color: Color(0xFF334155), width: 1),
                              ),
                              child: const Text(
                                'HEBDOMADAIRE',
                                style: TextStyle(
                                  fontFamily: 'Plus Jakarta Sans',
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                  color: Color(0xFFcbd5e1),
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Container(
                          width: double.infinity,
                          height: 180,
                          decoration: BoxDecoration(
                            color: const Color(0xFF0f172a),
                            borderRadius: BorderRadius.circular(40),
                            border: Border.all(color: Color(0xFF1e293b)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.15),
                                blurRadius: 16,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: GestureDetector(
                            onTapDown: (details) {
                              final box = context.findRenderObject() as RenderBox;
                              final localPosition = box.globalToLocal(details.globalPosition);
                              final dayWidth = box.size.width / 7;
                              final dayIndex = (localPosition.dx / dayWidth).floor().clamp(0, 6);
                              setState(() {
                                _selectedDayIndex = dayIndex;
                              });
                            },
                            child: AnimatedBuilder(
                              animation: _chartAnimation,
                              builder: (context, child) {
                                return CustomPaint(
                                  painter: _ExpenseChartPainter(
                                    animationValue: _chartAnimation.value,
                                    selectedDayIndex: _selectedDayIndex,
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.only(top: 16, left: 8, right: 8, bottom: 24),
                                    child: Align(
                                      alignment: Alignment.bottomCenter,
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: const [
                                          _ChartLabel('LUN'),
                                          _ChartLabel('MAR'),
                                          _ChartLabel('MER'),
                                          _ChartLabel('JEU'),
                                          _ChartLabel('VEN'),
                                          _ChartLabel('SAM'),
                                          _ChartLabel('DIM'),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Transactions récentes
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Transactions Récentes',
                          style: TextStyle(
                            fontFamily: 'Plus Jakarta Sans',
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: Colors.white,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(builder: (context) => const TransactionsPage()),
                            );
                          },
                          child: const Text(
                            'Voir tout',
                            style: TextStyle(
                              fontFamily: 'Plus Jakarta Sans',
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Color(0xFF0ea5e9),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Column(
                      children: [
                        _AnimatedTransactionCard(
                          animation: _transactionAnimations[0],
                          icon: Icons.shopping_cart,
                          iconBg: const Color(0xFFFFB300),
                          iconColor: const Color(0xFFFFB300),
                          title: 'Supermarché Casino',
                          subtitle: '14:20 • Alimentaire',
                          amount: '-50,00€',
                        ),
                        const SizedBox(height: 12),
                        _AnimatedTransactionCard(
                          animation: _transactionAnimations[1],
                          icon: Icons.local_gas_station,
                          iconBg: const Color(0xFF38BDF8),
                          iconColor: const Color(0xFF38BDF8),
                          title: 'Total Énergie',
                          subtitle: 'Hier • Transport',
                          amount: '-40,00€',
                        ),
                        const SizedBox(height: 12),
                        _AnimatedTransactionCard(
                          animation: _transactionAnimations[2],
                          icon: Icons.restaurant,
                          iconBg: const Color(0xFFF43F5E),
                          iconColor: const Color(0xFFF43F5E),
                          title: 'Le Petit Bistrot',
                          subtitle: 'Hier • Loisirs',
                          amount: '-25,00€',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Navigation bar
            const _DashboardNavBar(),
          ],
        ),
      ),
    );
  }
}

class _ChartLabel extends StatelessWidget {
  final String label;
  const _ChartLabel(this.label);
  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        fontFamily: 'Plus Jakarta Sans',
        fontWeight: FontWeight.bold,
        fontSize: 11,
        color: Color(0xFF64748b),
        letterSpacing: 1.2,
      ),
    );
  }
}

class _ExpenseChartPainter extends CustomPainter {
  final double animationValue;
  final int? selectedDayIndex;

  _ExpenseChartPainter({
    required this.animationValue,
    this.selectedDayIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Définition des points de données pour chaque jour
    final dataPoints = [
      Offset(size.width * 0.07, size.height * 0.8),  // LUN
      Offset(size.width * 0.21, size.height * 0.45), // MAR
      Offset(size.width * 0.36, size.height * 0.55), // MER
      Offset(size.width * 0.50, size.height * 0.15), // JEU (pic)
      Offset(size.width * 0.64, size.height * 0.35), // VEN
      Offset(size.width * 0.79, size.height * 0.75), // SAM
      Offset(size.width * 0.93, size.height * 0.2),  // DIM
    ];

    final paint = Paint()
      ..color = const Color(0xFF38bdf8)
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();
    path.moveTo(dataPoints[0].dx, dataPoints[0].dy);

    for (int i = 0; i < dataPoints.length - 1; i++) {
      final current = dataPoints[i];
      final next = dataPoints[i + 1];
      final controlPoint = Offset(
        (current.dx + next.dx) / 2,
        (current.dy + next.dy) / 2,
      );
      path.quadraticBezierTo(controlPoint.dx, controlPoint.dy, next.dx, next.dy);
    }

    // Créer un PathMetrics pour l'animation progressive
    final pathMetrics = path.computeMetrics();
    final animatedPath = Path();
    
    for (final metric in pathMetrics) {
      final extractPath = metric.extractPath(0, metric.length * animationValue);
      animatedPath.addPath(extractPath, Offset.zero);
    }

    // Dessiner la ligne principale
    canvas.drawPath(animatedPath, paint);

    // Effet néon avec animation
    if (animationValue > 0.3) {
      final neonPaint = Paint()
        ..color = const Color(0xFF38bdf8).withOpacity(0.3 * animationValue)
        ..strokeWidth = 10
        ..style = PaintingStyle.stroke
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      canvas.drawPath(animatedPath, neonPaint);
    }

    // Dessiner les points avec animation
    for (int i = 0; i < dataPoints.length; i++) {
      final pointProgress = ((animationValue * 7) - i).clamp(0.0, 1.0);
      if (pointProgress > 0) {
        final point = dataPoints[i];
        final isSelected = selectedDayIndex == i;
        
        // Point extérieur
        final outerRadius = isSelected ? 12.0 : 8.0;
        final outerPaint = Paint()
          ..color = const Color(0xFF38bdf8).withOpacity(pointProgress);
        canvas.drawCircle(point, outerRadius * pointProgress, outerPaint);
        
        // Point intérieur
        final innerRadius = isSelected ? 5.0 : 3.0;
        final innerPaint = Paint()
          ..color = const Color(0xFF020617).withOpacity(pointProgress);
        canvas.drawCircle(point, innerRadius * pointProgress, innerPaint);
        
        // Effet de pulsation pour le jour sélectionné
        if (isSelected) {
          final pulsePaint = Paint()
            ..color = const Color(0xFF38bdf8).withOpacity(0.2)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2;
          canvas.drawCircle(point, 16 * pointProgress, pulsePaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ExpenseChartPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue ||
           oldDelegate.selectedDayIndex != selectedDayIndex;
  }
}

class _AnimatedTransactionCard extends StatefulWidget {
  final Animation<double> animation;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String amount;

  const _AnimatedTransactionCard({
    required this.animation,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.amount,
  });

  @override
  State<_AnimatedTransactionCard> createState() => _AnimatedTransactionCardState();
}

class _AnimatedTransactionCardState extends State<_AnimatedTransactionCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.animation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset((1 - widget.animation.value) * 50, 0),
          child: Opacity(
            opacity: widget.animation.value,
            child: child,
          ),
        );
      },
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTap: () {
            // Navigation vers les détails de la transaction
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            transform: Matrix4.identity()
              ..translate(0.0, _isHovered ? -4.0 : 0.0)
              ..scale(_isHovered ? 1.02 : 1.0),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF0f172a),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: _isHovered
                    ? widget.iconBg.withOpacity(0.3)
                    : const Color(0xFF1e293b),
                width: 1,
              ),
              boxShadow: _isHovered
                  ? [
                      BoxShadow(
                        color: widget.iconBg.withOpacity(0.2),
                        blurRadius: 20,
                        spreadRadius: 0,
                        offset: const Offset(0, 8),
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
                    color: widget.iconBg.withOpacity(_isHovered ? 0.2 : 0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: widget.iconBg.withOpacity(_isHovered ? 0.4 : 0.2),
                      width: 1,
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      widget.icon,
                      color: widget.iconColor,
                      size: 28,
                    ),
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
                          fontFamily: 'Plus Jakarta Sans',
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.subtitle,
                        style: const TextStyle(
                          fontFamily: 'Plus Jakarta Sans',
                          fontWeight: FontWeight.w500,
                          fontSize: 12,
                          color: Color(0xFF64748b),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  widget.amount,
                  style: const TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
                if (_isHovered)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Icon(
                      Icons.arrow_forward_ios,
                      color: widget.iconBg,
                      size: 16,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TransactionCard extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String amount;
  const _TransactionCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.amount,
  });
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0f172a),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFF1e293b), width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconBg.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: iconBg.withOpacity(0.2), width: 1),
            ),
            child: Center(
              child: Icon(icon, color: iconColor, size: 28),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                    color: Color(0xFF64748b),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            amount,
            style: const TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
class _DashboardNavBar extends StatelessWidget {
  const _DashboardNavBar();
  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 16,
      right: 16,
      bottom: 16,
      child: Container(
        height: 72,
        decoration: BoxDecoration(
          color: const Color(0xCC0f172a),
          borderRadius: BorderRadius.circular(40),
          border: Border.all(color: Colors.white10, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: const Color(0xFF0ea5e9),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0ea5e9).withOpacity(0.3),
                    blurRadius: 20,
                  ),
                ],
              ),
              child: const Icon(Icons.home, color: Color(0xFF020617), size: 28),
            ),
            IconButton(
              icon: const Icon(Icons.account_balance_wallet, color: Color(0xFF64748b), size: 28),
              onPressed: () {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const TransactionsPage()),
                  (route) => false,
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.track_changes, color: Color(0xFF0d59f2), size: 28),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => const SavingsGoalsPage()),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.notifications, color: Color(0xFF64748b), size: 28),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => const NotificationsPage()),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.analytics, color: Color(0xFF64748b), size: 28),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => const StatsPage()),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.settings, color: Color(0xFF64748b), size: 28),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => const ProfilePage()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

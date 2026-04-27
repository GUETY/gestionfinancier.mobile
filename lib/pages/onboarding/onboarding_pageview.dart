import 'package:flutter/material.dart';
import 'onboarding_etape_1.dart';
import 'onboarding_etape_2.dart';
import 'onboarding_etape_3.dart';
import '../../widgets/indicateurs_page.dart';

class OnboardingPageView extends StatefulWidget {
  const OnboardingPageView({super.key});

  @override
  State<OnboardingPageView> createState() => _OnboardingPageViewState();
}


class _OnboardingPageViewState extends State<OnboardingPageView> {
  final PageController _controller = PageController();
  int _pageActuelle = 0;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      OnboardingEtape1(onSuivant: () => _allerA(1)),
      OnboardingEtape2(onSuivant: () => _allerA(2)),
      const OnboardingEtape3(),
    ];
  }

  void _allerA(int index) {
    _controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 400),
      curve: Curves.ease,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PageView(
            controller: _controller,
            onPageChanged: (index) {
              setState(() {
                _pageActuelle = index;
              });
            },
            children: _pages,
          ),
          Positioned(
            bottom: 80,
            left: 0,
            right: 0,
            child: IndicateursPage(
              actif: _pageActuelle,
              total: _pages.length,
              onTap: _allerA,
            ),
          ),
        ],
      ),
    );
  }
}


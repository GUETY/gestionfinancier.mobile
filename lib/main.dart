import 'package:flutter/material.dart';
import 'services/wake_up_service.dart';
import 'package:provider/provider.dart';
import 'package:app_links/app_links.dart';
import 'dart:async';
import 'pages/auth/nouveau_mot_de_passe_page.dart';
import 'themes/theme_app.dart';
import 'pages/onboarding/onboarding_pageview.dart';
import 'pages/dashboard/dashboard_page.dart';
import 'pages/stats/stats_page.dart';
import 'pages/profile/profile_page.dart';
import 'pages/transactions/transactions_page.dart';
import 'pages/notifications/notifications_page.dart';
import 'pages/goals/savings_goals_page.dart';
import 'providers/auth_provider.dart';
import 'providers/dashboard_provider.dart';
import 'providers/transaction_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/carte_provider.dart';
import 'utils/notification_helper.dart';

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

class DeepLinkResetState {
  static String? pendingToken;
}


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialisation notifications locales
  NotificationHelper.init();
  await WakeUpLoader.runWithWakeUp();
}

class WakeUpLoader {
  static Future<void> runWithWakeUp() async {
    runApp(const LoadingScreen());
    await WakeUpService.wakeUpServer();
    runApp(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => DashboardProvider()),
          ChangeNotifierProvider(create: (_) => TransactionProvider()),
          ChangeNotifierProvider(create: (_) => NotificationProvider()),
          ChangeNotifierProvider(create: (_) => CarteProvider()),
        ],
        child: const MonApp(),
      ),
    );
  }
}

class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 24),
              Text(
                'Connexion au serveur...',
                style: TextStyle(fontSize: 18, color: Colors.black54),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class MonApp extends StatefulWidget {
  const MonApp({super.key});

  @override
  State<MonApp> createState() => _MonAppState();
}

class _MonAppState extends State<MonApp> {
  AppLinks? _appLinks;
  StreamSubscription? _sub;
  String? _lastOpenedToken;

  void _ouvrirEcranResetAvecToken(String token) {
    if (token.isEmpty) return;
    if (_lastOpenedToken == token) return;

    _lastOpenedToken = token;
    DeepLinkResetState.pendingToken = token;

    final nav = appNavigatorKey.currentState;
    if (nav != null) {
      DeepLinkResetState.pendingToken = null;
      nav.push(
        MaterialPageRoute(
          builder: (context) => NouveauMotDePassePage(token: token),
        ),
      );
    }
  }

  void _ouvrirEcranResetDepuisUri(Uri? uri) {
    if (uri == null) return;
    debugPrint('[DEEP LINK] Lien reçu : ${uri.toString()}');

    String token = '';

    // Cas 1: gestionfinancier://reset-password/<token>
    if (uri.host == 'reset-password' && uri.pathSegments.isNotEmpty) {
      token = uri.pathSegments.first;
    }

    // Cas 2: https://.../reset-password/<token>
    if (token.isEmpty &&
        uri.pathSegments.isNotEmpty &&
        uri.pathSegments.first == 'reset-password') {
      token = uri.pathSegments.length > 1 ? uri.pathSegments[1] : '';
    }

    debugPrint('[DEEP LINK] Token extrait : $token');
    _ouvrirEcranResetAvecToken(token);
  }

  @override
  void initState() {
    super.initState();
    _appLinks = AppLinks();

    // Gère le lien qui lance l'application lorsqu'elle était fermée
    _appLinks!.getInitialLink().then(_ouvrirEcranResetDepuisUri);

    // Gère les liens reçus quand l'application est déjà ouverte
    _sub = _appLinks!.uriLinkStream.listen(_ouvrirEcranResetDepuisUri);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: appNavigatorKey,
      title: 'Gestion Financier',
      theme: themeSombre,
      home: const SplashScreen(),
      debugShowCheckedModeBanner: false,
      routes: {
        '/dashboard': (context) => const DashboardPage(),
        '/transactions': (context) => const TransactionsPage(),
        '/goals': (context) => const SavingsGoalsPage(),
        '/notifications': (context) => const NotificationsPage(),
        '/stats': (context) => const StatsPage(),
        '/profile': (context) => const ProfilePage(),
      },
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _verifierConnexion();
  }

  Future<void> _verifierConnexion() async {
    await Future.delayed(const Duration(seconds: 1)); // Petit délai pour l'effet splash

    final pendingToken = DeepLinkResetState.pendingToken;
    if (pendingToken != null && pendingToken.isNotEmpty) {
      DeepLinkResetState.pendingToken = null;
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => NouveauMotDePassePage(token: pendingToken),
        ),
      );
      return;
    }
    
    if (!mounted) return;
    
    final authProvider = context.read<AuthProvider>();
    await authProvider.verifierConnexion();

    if (!mounted) return;

    if (authProvider.estConnecte) {
      // L'utilisateur est connecté, aller au dashboard
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const DashboardPage()),
      );
    } else {
      // L'utilisateur n'est pas connecté, aller au onboarding
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const OnboardingPageView()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: const Color(0xFF0ea5e9).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(32),
              ),
              child: const Icon(
                Icons.analytics_outlined,
                color: Color(0xFF0ea5e9),
                size: 50,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Gestion Financier',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            const CircularProgressIndicator(
              color: Color(0xFF0ea5e9),
            ),
          ],
        ),
      ),
    );
  }
}



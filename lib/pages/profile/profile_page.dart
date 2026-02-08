import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import 'dart:convert';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';
import '../../services/api_config.dart';
import '../../utils/currency_helper.dart';
import '../../utils/localization_helper.dart';
import 'currency_selector_modal.dart';
import 'language_selector_modal.dart';
import 'personal_info_page.dart';
import 'security_page.dart';
import 'logout_success_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String _currency = 'EUR';
  String _language = 'fr';
  String _theme = 'sombre'; // Par défaut sombre
  Uint8List? _profileImage;
  final ImagePicker _picker = ImagePicker();
  final ApiService _apiService = ApiService();
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    // Charger les données après que le widget soit construit
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadUserData();
    });
  }

  Future<void> _loadUserData() async {
    try {
      final authProvider = context.read<AuthProvider>();
      final utilisateur = authProvider.utilisateur;
      
      if (utilisateur != null) {
        // Charger la photo
        if (utilisateur['photoProfil'] != null) {
          final base64String = utilisateur['photoProfil'] as String;
          if (base64String.isNotEmpty) {
            final bytes = base64Decode(base64String);
            if (mounted) {
              setState(() {
                _profileImage = bytes;
              });
            }
          }
        }
        
        // Charger la devise
        if (utilisateur['devise'] != null) {
          if (mounted) {
            setState(() {
              _currency = utilisateur['devise'];
            });
          }
        }
        
        // Charger la langue
        if (utilisateur['langue'] != null) {
          if (mounted) {
            setState(() {
              _language = utilisateur['langue'];
            });
          }
        }
        
        // Charger le thème
        if (utilisateur['theme'] != null) {
          if (mounted) {
            setState(() {
              _theme = utilisateur['theme'];
            });
          }
        }
      }
    } catch (e) {
      print('Erreur lors du chargement des données: $e');
    }
  }

  Future<void> _saveCurrency(String currencyCode) async {
    try {
      final token = await _apiService.getToken();
      if (token == null) return;

      final url = Uri.parse('${ApiConfig.baseUrl}/api/utilisateurs/profil');
      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };

      final body = json.encode({
        'devise': currencyCode,
      });

      final response = await http.put(url, headers: headers, body: body);

      if (response.statusCode == 200) {
        // Mettre à jour immédiatement l'état local
        if (mounted) {
          setState(() {
            _currency = currencyCode;
          });
        }
        
        // Mettre à jour le provider en arrière-plan
        context.read<AuthProvider>().verifierConnexion();
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erreur: ${response.statusCode}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _saveLanguage(String languageCode) async {
    try {
      final token = await _apiService.getToken();
      if (token == null) return;

      final url = Uri.parse('${ApiConfig.baseUrl}/api/utilisateurs/profil');
      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };

      final body = json.encode({
        'langue': languageCode,
      });

      final response = await http.put(url, headers: headers, body: body);

      if (response.statusCode == 200) {
        // Mettre à jour immédiatement l'état local
        if (mounted) {
          setState(() {
            _language = languageCode;
          });
        }
        
        // Mettre à jour le provider en arrière-plan
        context.read<AuthProvider>().verifierConnexion();
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erreur: ${response.statusCode}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _saveTheme(String themeMode) async {
    try {
      print('🎨 Changement de thème vers: $themeMode');
      
      final token = await _apiService.getToken();
      if (token == null) {
        print('❌ Token manquant');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Vous devez être connecté'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      final url = Uri.parse('${ApiConfig.baseUrl}/api/utilisateurs/profil');
      print('📡 URL: $url');
      
      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };

      final body = json.encode({
        'theme': themeMode,
      });
      
      print('📦 Body: $body');

      final response = await http.put(url, headers: headers, body: body);
      
      print('📥 Response status: ${response.statusCode}');
      print('📥 Response body: ${response.body}');

      if (response.statusCode == 200) {
        // Mettre à jour immédiatement l'état local
        if (mounted) {
          setState(() {
            _theme = themeMode;
          });
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Thème changé en ${themeMode == "sombre" ? "mode sombre" : "mode clair"}'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
            ),
          );
        }
        
        // Mettre à jour le provider en arrière-plan
        context.read<AuthProvider>().verifierConnexion();
      } else {
        print('❌ Erreur HTTP: ${response.statusCode}');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erreur ${response.statusCode}: ${response.body}'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 4),
            ),
          );
        }
      }
    } catch (e) {
      print('❌ Exception lors du changement de thème: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  Future<void> _uploadPhoto(Uint8List imageBytes) async {
    setState(() {
      _isUploading = true;
    });

    try {
      final token = await _apiService.getToken();
      if (token == null) {
        throw Exception('Token non disponible');
      }

      // Convertir l'image en base64
      final base64Image = base64Encode(imageBytes);

      final url = Uri.parse('${ApiConfig.baseUrl}/api/utilisateurs/profil');
      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };

      final body = json.encode({
        'photoProfil': base64Image,
      });

      final response = await http.put(url, headers: headers, body: body);

      if (response.statusCode == 200) {
        // Mettre à jour le provider
        if (mounted) {
          await context.read<AuthProvider>().verifierConnexion();
          
          // Recharger les données depuis le provider
          await _loadUserData();
          
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Photo de profil mise à jour avec succès',
                style: TextStyle(fontFamily: 'Space Grotesk'),
              ),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } else {
        throw Exception('Erreur lors de la mise à jour');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Erreur: ${e.toString()}',
              style: const TextStyle(fontFamily: 'Space Grotesk'),
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  Future<void> _pickImage() async {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1e2638),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.grey[600],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Text(
              'Changer la photo de profil',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'Space Grotesk',
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF0d59f2).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.camera_alt, color: Color(0xFF0d59f2)),
              ),
              title: const Text(
                'Prendre une photo',
                style: TextStyle(color: Colors.white, fontFamily: 'Space Grotesk'),
              ),
              onTap: () async {
                Navigator.pop(context);
                final XFile? image = await _picker.pickImage(
                  source: ImageSource.camera,
                  imageQuality: 80,
                );
                if (image != null) {
                  final bytes = await image.readAsBytes();
                  setState(() {
                    _profileImage = bytes;
                  });
                  // Uploader la photo vers le backend
                  await _uploadPhoto(bytes);
                }
              },
            ),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF0d59f2).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.photo_library, color: Color(0xFF0d59f2)),
              ),
              title: const Text(
                'Choisir dans la galerie',
                style: TextStyle(color: Colors.white, fontFamily: 'Space Grotesk'),
              ),
              onTap: () async {
                Navigator.pop(context);
                final XFile? image = await _picker.pickImage(
                  source: ImageSource.gallery,
                  imageQuality: 80,
                );
                if (image != null) {
                  final bytes = await image.readAsBytes();
                  setState(() {
                    _profileImage = bytes;
                  });
                  // Uploader la photo vers le backend
                  await _uploadPhoto(bytes);
                }
              },
            ),
            if (_profileImage != null)
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.delete, color: Colors.red),
                ),
                title: const Text(
                  'Supprimer la photo',
                  style: TextStyle(color: Colors.white, fontFamily: 'Space Grotesk'),
                ),
                onTap: () {
                  Navigator.pop(context);
                  setState(() {
                    _profileImage = null;
                  });
                },
              ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101622),
      body: SafeArea(
        child: Column(
          children: [
            // TopAppBar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  Expanded(
                    child: Text(
                      LocalizationHelper.t('profil', _language),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'Space Grotesk',
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  // Profile Header
                  const SizedBox(height: 24),
                  Consumer<AuthProvider>(
                    builder: (context, authProvider, child) {
                      final utilisateur = authProvider.utilisateur;
                      final nom = utilisateur?['nom'] ?? '';
                      final prenom = utilisateur?['prenom'] ?? '';
                      final nomComplet = '$prenom $nom'.trim();
                      final email = utilisateur?['email'] ?? 'Email non disponible';
                      
                      return Column(
                        children: [
                          Center(
                            child: Stack(
                              children: [
                                Container(
                                  width: 120,
                                  height: 120,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Color(0xFF0d59f2), width: 3),
                                    gradient: _profileImage == null
                                        ? const LinearGradient(
                                            colors: [Color(0xFF1e293b), Color(0xFF0f172a)],
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                          )
                                        : null,
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFF0d59f2).withOpacity(0.3),
                                        blurRadius: 24,
                                      ),
                                    ],
                                    image: _profileImage != null
                                        ? DecorationImage(
                                            image: MemoryImage(_profileImage!),
                                            fit: BoxFit.cover,
                                          )
                                        : null,
                                  ),
                                  child: _profileImage == null
                                      ? const Icon(
                                          Icons.person,
                                          size: 60,
                                          color: Color(0xFF94a3b8),
                                        )
                                      : null,
                                ),
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: GestureDetector(
                                    onTap: _pickImage,
                                    child: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF0d59f2),
                                        shape: BoxShape.circle,
                                        border: Border.all(color: Color(0xFF101622), width: 3),
                                        boxShadow: [
                                          BoxShadow(
                                            color: const Color(0xFF0d59f2).withOpacity(0.5),
                                            blurRadius: 8,
                                          ),
                                        ],
                                      ),
                                      child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: 0,
                                  right: 0,
                                  child: Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF10b981),
                                      shape: BoxShape.circle,
                                      border: Border.all(color: Color(0xFF101622), width: 3),
                                    ),
                                    child: const Icon(Icons.verified, color: Colors.white, size: 16),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          Center(
                            child: Column(
                              children: [
                                Text(
                                  nomComplet.isNotEmpty ? nomComplet : 'Utilisateur',
                                  style: const TextStyle(
                                    fontFamily: 'Space Grotesk',
                                    fontWeight: FontWeight.bold,
                                    fontSize: 26,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: const Color(0x330d59f2),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: const Color(0x330d59f2)),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: const [
                                      Icon(Icons.stars, color: Color(0xFF0d59f2), size: 18),
                                      SizedBox(width: 6),
                                      Text(
                                        'MEMBRE PREMIUM',
                                        style: TextStyle(
                                          color: Color(0xFF0d59f2),
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          letterSpacing: 1.2,
                                          fontFamily: 'Space Grotesk',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  // Section: Compte
                  _SectionTitle('COMPTE'),
                  _ProfileTile(
                    icon: Icons.person,
                    label: LocalizationHelper.t('informations_personnelles', _language),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (context) => const PersonalInfoPage()),
                      );
                    },
                  ),
                  _ProfileTile(
                    icon: Icons.lock,
                    label: LocalizationHelper.t('securite', _language),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (context) => const SecurityPage()),
                      );
                    },
                  ),
                  // Section: Préférences
                  const SizedBox(height: 24),
                  _SectionTitle('PRÉFÉRENCES'),
                  _ProfileTile(
                    icon: Icons.payments,
                    label: LocalizationHelper.t('devise', _language),
                    trailing: Text(
                      '$_currency (${CurrencyHelper.getSymbol(_currency)})',
                      style: const TextStyle(color: Color(0xFF90a4cb), fontFamily: 'Space Grotesk', fontWeight: FontWeight.bold)
                    ),
                    onTap: () async {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (context) => CurrencySelectorModal(
                          selectedCurrency: _currency,
                          onConfirm: (val) async {
                            await _saveCurrency(val);
                          },
                        ),
                      );
                    },
                  ),
                  _ProfileTile(
                    icon: Icons.language,
                    label: LocalizationHelper.t('langue', _language),
                    trailing: Text(
                      _language == 'fr'
                          ? 'Français'
                          : _language == 'en'
                              ? 'English'
                              : _language == 'es'
                                  ? 'Español'
                                  : 'Deutsch',
                      style: const TextStyle(color: Color(0xFF90a4cb), fontFamily: 'Space Grotesk', fontWeight: FontWeight.bold),
                    ),
                    onTap: () async {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (context) => LanguageSelectorModal(
                          selectedLanguage: _language,
                          onConfirm: (val) async {
                            await _saveLanguage(val);
                          },
                        ),
                      );
                    },
                  ),
                  _ProfileTile(
                    icon: Icons.dark_mode,
                    label: LocalizationHelper.t('mode_sombre', _language),
                    trailing: Switch(
                      value: _theme == 'sombre',
                      onChanged: (value) async {
                        await _saveTheme(value ? 'sombre' : 'clair');
                      },
                      activeColor: const Color(0xFF0d59f2),
                    ),
                  ),
                  // Section: Support
                  const SizedBox(height: 24),
                  _SectionTitle('SUPPORT'),
                  _ProfileTile(
                    icon: Icons.help_center,
                    label: "Centre d'aide",
                    onTap: () {},
                  ),
                  _ProfileTile(
                    icon: Icons.mail,
                    label: 'Nous contacter',
                    onTap: () {},
                  ),
                  // Déconnexion
                  const SizedBox(height: 32),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0x1AF43F5E),
                        foregroundColor: const Color(0xFFF43F5E),
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: const BorderSide(color: Color(0x33F43F5E)),
                        ),
                        elevation: 0,
                      ),
                      icon: const Icon(Icons.logout),
                      label: Text(LocalizationHelper.t('deconnexion', _language), style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Space Grotesk', fontSize: 16)),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (context) => const LogoutSuccessPage()),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Center(
                    child: Text(
                      'Version 2.4.0 (Build 892)',
                      style: TextStyle(color: Color(0xFF64748b), fontSize: 12, fontFamily: 'Space Grotesk'),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 0, 8),
      child: Text(
        title,
        style: const TextStyle(
          color: Color(0xFF90a4cb),
          fontWeight: FontWeight.bold,
          fontSize: 13,
          letterSpacing: 2,
          fontFamily: 'Space Grotesk',
        ),
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget? trailing;
  final VoidCallback? onTap;
  const _ProfileTile({required this.icon, required this.label, this.trailing, this.onTap});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Material(
        color: const Color(0xFF181F2F),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0x220d59f2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: const Color(0xFF0d59f2), size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                      fontFamily: 'Space Grotesk',
                    ),
                  ),
                ),
                if (trailing != null) trailing!,
                if (trailing == null)
                  const Icon(Icons.chevron_right, color: Color(0xFF64748b)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

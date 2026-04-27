import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import 'dart:convert';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';
import '../../services/api_config.dart';

class PersonalInfoPage extends StatefulWidget {
  const PersonalInfoPage({super.key});

  @override
  State<PersonalInfoPage> createState() => _PersonalInfoPageState();
}

class _PersonalInfoPageState extends State<PersonalInfoPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _birthController = TextEditingController();
  Uint8List? _profileImage;
  XFile? _selectedImageFile;
  final ImagePicker _picker = ImagePicker();
  final ApiService _apiService = ApiService();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _chargerDonneesUtilisateur();
  }

  void _chargerDonneesUtilisateur() {
    final authProvider = context.read<AuthProvider>();
    final utilisateur = authProvider.utilisateur;
    
    if (utilisateur != null) {
      _nameController.text = '${utilisateur['nom'] ?? ''} ${utilisateur['prenom'] ?? ''}'.trim();
      _emailController.text = utilisateur['email'] ?? '';
      _phoneController.text = utilisateur['telephone'] ?? '';
      
      // Convertir la date ISO en format DD/MM/YYYY
      if (utilisateur['dateNaissance'] != null) {
        try {
          final dateStr = utilisateur['dateNaissance'].toString();
          final date = DateTime.parse(dateStr);
          _birthController.text = '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
        } catch (e) {
          _birthController.text = utilisateur['dateNaissance'] ?? '';
        }
      }
      
      // Charger la photo de profil si elle existe
      if (utilisateur['photoProfil'] != null) {
        try {
          final base64String = utilisateur['photoProfil'] as String;
          if (base64String.isNotEmpty) {
            final bytes = base64Decode(base64String);
            setState(() {
              _profileImage = bytes;
            });
          }
        } catch (e) {
          debugPrint('Erreur lors du chargement de la photo: $e');
        }
      }
    }
  }

  Future<void> _enregistrerModifications() async {
    if (_isSaving) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final nameParts = _nameController.text.trim().split(' ');
      final prenom = nameParts.isNotEmpty ? nameParts.first : '';
      final nom = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';

      final token = await _apiService.getToken();
      if (token == null) {
        throw Exception('Token non disponible. Veuillez vous reconnecter.');
      }

      final url = Uri.parse('${ApiConfig.baseUrl}/api/utilisateurs/profil');
      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };

      final body = {
        'nom': nom.isNotEmpty ? nom : prenom,
        'prenom': prenom,
        'email': _emailController.text.trim(),
        'telephone': _phoneController.text.trim(),
        'dateNaissance': _birthController.text.trim(),
      };

      // Ajouter la photo si elle a été modifiée
      if (_profileImage != null && _selectedImageFile != null) {
        body['photoProfil'] = base64Encode(_profileImage!);
      }

      final response = await http.put(
        url,
        headers: headers,
        body: json.encode(body),
      );

      if (response.statusCode == 200) {
        // Mettre à jour le provider
        if (mounted) {
          await context.read<AuthProvider>().verifierConnexion();
          
          // Afficher le dialog de succès animé
          _showSuccessDialog();
        }
      } else {
        final errorData = json.decode(response.body);
        final errorMessage = errorData['message'] ?? errorData['erreur'] ?? 'Erreur lors de la mise à jour';
        throw Exception('$errorMessage (Code: ${response.statusCode})');
      }
    } catch (e) {
      if (mounted) {
        // Afficher le message d'erreur détaillé
        final errorMessage = e.toString().replaceAll('Exception: ', '');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              errorMessage,
              style: const TextStyle(fontFamily: 'Space Grotesk'),
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _birthController.dispose();
    super.dispose();
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return _SuccessAnimationDialog(
          title: 'Succès !',
          message: 'Vos informations personnelles ont été mises à jour avec succès.',
          onClose: () {
            Navigator.of(context).pop(); // Fermer le dialog
            Navigator.of(context).pop(); // Retourner à la page profil et paramètres
          },
        );
      },
    );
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
                  color: const Color(0xFF0d59f2).withValues(alpha:0.2),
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
                    _selectedImageFile = image;
                  });
                }
              },
            ),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF0d59f2).withValues(alpha:0.2),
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
                    _selectedImageFile = image;
                  });
                }
              },
            ),
            if (_profileImage != null)
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha:0.2),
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
                    _selectedImageFile = null;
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
      appBar: AppBar(
        backgroundColor: const Color(0xFF101622),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Informations Personnelles',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontFamily: 'Space Grotesk',
            fontSize: 20,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        child: Column(
          children: [
            const SizedBox(height: 8),
            // Avatar + bouton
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
                          color: const Color(0xFF0d59f2).withValues(alpha:0.25),
                          blurRadius: 25,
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
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(30),
                        onTap: _pickImage,
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0d59f2),
                            shape: BoxShape.circle,
                            border: Border.all(color: Color(0xFF101622), width: 4),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF0d59f2).withValues(alpha:0.5),
                                blurRadius: 12,
                              ),
                            ],
                          ),
                          child: const Icon(Icons.photo_camera, color: Colors.white, size: 24),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: _pickImage,
              child: const Text(
                'Changer la photo',
                style: TextStyle(
                  color: Color(0xFF0d59f2),
                  fontFamily: 'Space Grotesk',
                  fontWeight: FontWeight.w500,
                  fontSize: 15,
                ),
              ),
            ),
            const SizedBox(height: 28),
            _InputField(
              label: 'Nom complet',
              icon: Icons.person,
              controller: _nameController,
              keyboardType: TextInputType.text,
            ),
            const SizedBox(height: 16),
            _InputField(
              label: 'Email',
              icon: Icons.mail,
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),
            _InputField(
              label: 'Numéro de téléphone',
              icon: Icons.call,
              controller: _phoneController,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 16),
            _InputField(
              label: 'Date de naissance',
              icon: Icons.cake,
              controller: _birthController,
              keyboardType: TextInputType.text,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0d59f2),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  textStyle: const TextStyle(
                    fontFamily: 'Space Grotesk',
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                  elevation: 4,
                  shadowColor: const Color(0xFF0d59f2).withValues(alpha:0.2),
                ),
                onPressed: _isSaving ? null : _enregistrerModifications,
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text('Enregistrer les modifications'),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  final String label;
  final IconData icon;
  final TextEditingController controller;
  final TextInputType keyboardType;

  const _InputField({
    required this.label,
    required this.icon,
    required this.controller,
    required this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            color: Color(0xFF64748b),
            fontWeight: FontWeight.bold,
            fontSize: 12,
            letterSpacing: 1.2,
            fontFamily: 'Space Grotesk',
          ),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1a2234),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Color(0x1AFFFFFF)),
          ),
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Icon(icon, color: const Color(0xFF64748b)),
              ),
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: keyboardType,
                  style: const TextStyle(
                    color: Colors.white,
                    fontFamily: 'Space Grotesk',
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// Widget pour l'animation de succès
class _SuccessAnimationDialog extends StatefulWidget {
  final String title;
  final String message;
  final VoidCallback onClose;

  const _SuccessAnimationDialog({
    required this.title,
    required this.message,
    required this.onClose,
  });

  @override
  State<_SuccessAnimationDialog> createState() => _SuccessAnimationDialogState();
}

class _SuccessAnimationDialogState extends State<_SuccessAnimationDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.elasticOut,
      ),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
      ),
    );

    _animationController.forward();

    // Fermer automatiquement après 2 secondes
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        widget.onClose();
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: const Color(0xFF1e293b),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFF334155)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Animated Success Icon with Glow
            AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                return Transform.scale(
                  scale: _scaleAnimation.value,
                  child: Opacity(
                    opacity: _fadeAnimation.value,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Outer glow (pulse animation)
                        Container(
                          width: 128,
                          height: 128,
                          decoration: BoxDecoration(
                            color: const Color(0xFF22c55e).withValues(alpha:0.2),
                            shape: BoxShape.circle,
                          ),
                        ),
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: const Color(0xFF22c55e).withValues(alpha:0.3),
                            shape: BoxShape.circle,
                          ),
                        ),
                        // Main icon circle
                        Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            color: const Color(0xFF22c55e),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF22c55e).withValues(alpha:0.4),
                                blurRadius: 30,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 60,
                              weight: 700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            // Title
            FadeTransition(
              opacity: _fadeAnimation,
              child: Text(
                widget.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Space Grotesk',
                  fontWeight: FontWeight.bold,
                  fontSize: 28,
                  color: Colors.white,
                  letterSpacing: -0.5,
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Description
            FadeTransition(
              opacity: _fadeAnimation,
              child: Text(
                widget.message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Space Grotesk',
                  fontWeight: FontWeight.normal,
                  fontSize: 16,
                  color: Color(0xFF94a3b8),
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}



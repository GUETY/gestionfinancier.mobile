import 'package:flutter/material.dart';

class LanguageSelectorModal extends StatefulWidget {
  final String selectedLanguage;
  final Future<void> Function(String) onConfirm;
  const LanguageSelectorModal({super.key, required this.selectedLanguage, required this.onConfirm});

  @override
  State<LanguageSelectorModal> createState() => _LanguageSelectorModalState();
}

class _LanguageSelectorModalState extends State<LanguageSelectorModal> {
  late String _selected;
  bool _isLoading = false;
  final List<_Language> _languages = const [
    _Language('Français', 'fr', '🇫🇷'),
    _Language('English', 'en', '🇺🇸'),
    _Language('Español', 'es', '🇪🇸'),
    _Language('Deutsch', 'de', '🇩🇪'),
  ];

  @override
  void initState() {
    super.initState();
    _selected = widget.selectedLanguage;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: MediaQuery.of(context).viewInsets,
      child: Container(
        decoration: const BoxDecoration(
          color: Color(0xF21E2233),
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Sélection de la Langue',
                    style: TextStyle(
                      fontFamily: 'Space Grotesk',
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                      color: Colors.white,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white70),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            ..._languages.map((l) => _LanguageTile(
                  language: l,
                  selected: _selected == l.code,
                  isLoading: _isLoading,
                  onTap: () async {
                    if (_isLoading) return;
                    final navigator = Navigator.of(context);
                    setState(() {
                      _selected = l.code;
                      _isLoading = true;
                    });
                    await widget.onConfirm(l.code);
                    if (mounted) {
                      navigator.pop();
                    }
                  },
                )),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _Language {
  final String name;
  final String code;
  final String flag;
  const _Language(this.name, this.code, this.flag);
}

class _LanguageTile extends StatelessWidget {
  final _Language language;
  final bool selected;
  final bool isLoading;
  final VoidCallback onTap;
  const _LanguageTile({required this.language, required this.selected, required this.isLoading, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          decoration: BoxDecoration(
            color: selected ? const Color(0x220d59f2) : const Color(0xFF232B3E).withValues(alpha:0.5),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? const Color(0xFF0d59f2) : Colors.transparent,
              width: 2,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: const Color(0xFF0d59f2).withValues(alpha:0.25),
                      blurRadius: 12,
                    ),
                  ]
                : [],
          ),
          child: Row(
            children: [
              Text(
                language.flag,
                style: const TextStyle(fontSize: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  language.name,
                  style: TextStyle(
                    color: selected ? Colors.white : Colors.white.withValues(alpha:0.85),
                    fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                    fontSize: 18,
                    fontFamily: 'Space Grotesk',
                  ),
                ),
              ),
              if (isLoading && selected)
                const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Color(0xFF0d59f2),
                  ),
                )
              else if (selected)
                Container(
                  width: 28,
                  height: 28,
                  decoration: const BoxDecoration(
                    color: Color(0xFF0d59f2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, color: Colors.white, size: 18),
                )
              else
                const SizedBox(width: 28, height: 28),
            ],
          ),
        ),
      ),
    );
  }
}



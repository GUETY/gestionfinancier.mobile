import 'package:flutter/material.dart';

class LanguageSelectorModal extends StatefulWidget {
  final String selectedLanguage;
  final void Function(String) onConfirm;
  const LanguageSelectorModal({super.key, required this.selectedLanguage, required this.onConfirm});

  @override
  State<LanguageSelectorModal> createState() => _LanguageSelectorModalState();
}

class _LanguageSelectorModalState extends State<LanguageSelectorModal> {
  late String _selected;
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
                  onTap: () => setState(() => _selected = l.code),
                )),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0d59f2),
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                  shadowColor: const Color(0xFF0d59f2).withOpacity(0.2),
                ),
                onPressed: () {
                  widget.onConfirm(_selected);
                  Navigator.of(context).pop();
                },
                child: const Text('Confirmer', style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Space Grotesk', fontSize: 17)),
              ),
            ),
            const SizedBox(height: 16),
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
  final VoidCallback onTap;
  const _LanguageTile({required this.language, required this.selected, required this.onTap});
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
            color: selected ? const Color(0x220d59f2) : const Color(0xFF232B3E).withOpacity(0.5),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? const Color(0xFF0d59f2) : Colors.transparent,
              width: 2,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: const Color(0xFF0d59f2).withOpacity(0.25),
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
                    color: selected ? Colors.white : Colors.white.withOpacity(0.85),
                    fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                    fontSize: 18,
                    fontFamily: 'Space Grotesk',
                  ),
                ),
              ),
              selected
                  ? Container(
                      width: 28,
                      height: 28,
                      decoration: const BoxDecoration(
                        color: Color(0xFF0d59f2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.check, color: Colors.white, size: 18),
                    )
                  : const SizedBox(width: 28, height: 28),
            ],
          ),
        ),
      ),
    );
  }
}

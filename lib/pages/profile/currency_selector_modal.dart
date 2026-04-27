import 'package:flutter/material.dart';

class CurrencySelectorModal extends StatefulWidget {
  final String selectedCurrency;
  final Future<void> Function(String) onConfirm;
  const CurrencySelectorModal({super.key, required this.selectedCurrency, required this.onConfirm});

  @override
  State<CurrencySelectorModal> createState() => _CurrencySelectorModalState();
}

class _CurrencySelectorModalState extends State<CurrencySelectorModal> {
  late String _selected;
  bool _isLoading = false;
  final List<_Currency> _currencies = const [
    _Currency('Franc CFA (BCEAO)', 'XOF', 'CFA'),
    _Currency('Franc CFA (BEAC)', 'XAF', 'CFA'),
    _Currency('Euro', 'EUR', '€'),
    _Currency('Dollar US', 'USD', '\$'),
    _Currency('Livre Sterling', 'GBP', '£'),
    _Currency('Yen Japonais', 'JPY', '¥'),
  ];

  @override
  void initState() {
    super.initState();
    _selected = widget.selectedCurrency;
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
                    'Sélection de la Devise',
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
            ..._currencies.map((c) => _CurrencyTile(
                  currency: c,
                  selected: _selected == c.code,
                  isLoading: _isLoading,
                  onTap: () async {
                    if (_isLoading) return;
                    final navigator = Navigator.of(context);
                    setState(() {
                      _selected = c.code;
                      _isLoading = true;
                    });
                    await widget.onConfirm(c.code);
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

class _Currency {
  final String name;
  final String code;
  final String symbol;
  const _Currency(this.name, this.code, this.symbol);
}

class _CurrencyTile extends StatelessWidget {
  final _Currency currency;
  final bool selected;
  final bool isLoading;
  final VoidCallback onTap;
  const _CurrencyTile({required this.currency, required this.selected, required this.isLoading, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF232B3E) : const Color(0xFF232B3E).withValues(alpha:0.5),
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
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: selected ? const Color(0x330d59f2) : const Color(0x22ffffff),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    currency.symbol,
                    style: TextStyle(
                      color: selected ? const Color(0xFF0d59f2) : Colors.white70,
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                      fontFamily: 'Space Grotesk',
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      currency.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                        fontFamily: 'Space Grotesk',
                      ),
                    ),
                    Text(
                      currency.code,
                      style: const TextStyle(
                        color: Color(0xFF90a4cb),
                        fontWeight: FontWeight.w500,
                        fontSize: 13,
                        fontFamily: 'Space Grotesk',
                      ),
                    ),
                  ],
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
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFF64748b), width: 2),
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}



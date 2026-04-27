class CurrencyHelper {
  // Obtenir le symbole de la devise
  static String getSymbol(String? currencyCode) {
    switch (currencyCode?.toUpperCase()) {
      case 'XOF':
      case 'XAF':
        return 'CFA';
      case 'EUR':
        return '€';
      case 'USD':
        return '\$';
      case 'GBP':
        return '£';
      case 'JPY':
        return '¥';
      default:
        return 'CFA'; // Par défaut
    }
  }

  // Obtenir le nom complet de la devise
  static String getName(String? currencyCode) {
    switch (currencyCode?.toUpperCase()) {
      case 'XOF':
      case 'XAF':
        return 'Franc CFA';
      case 'EUR':
        return 'Euro';
      case 'USD':
        return 'Dollar US';
      case 'GBP':
        return 'Livre Sterling';
      case 'JPY':
        return 'Yen Japonais';
      default:
        return 'Franc CFA';
    }
  }

  // Formater un montant avec la devise
  static String formatAmount(double amount, String? currencyCode) {
    final symbol = getSymbol(currencyCode);
    final formattedAmount = amount.toStringAsFixed(0);
    
    // Pour XOF et XAF, mettre le symbole après
    if (currencyCode?.toUpperCase() == 'XOF' || currencyCode?.toUpperCase() == 'XAF') {
      return '$formattedAmount $symbol';
    }
    
    // Pour les autres devises
    return '$symbol$formattedAmount';
  }

  // Formater un montant avec signe +/- et devise
  static String formatAmountWithSign(double amount, String? currencyCode, {bool isExpense = false}) {
    final symbol = getSymbol(currencyCode);
    final sign = isExpense ? '-' : '+';
    final formattedAmount = amount.abs().toStringAsFixed(0);
    
    // Pour XOF et XAF, mettre le symbole après
    if (currencyCode?.toUpperCase() == 'XOF' || currencyCode?.toUpperCase() == 'XAF') {
      return '$sign$formattedAmount $symbol';
    }
    
    // Pour les autres devises
    return '$sign$symbol$formattedAmount';
  }

  // Obtenir le code devise par défaut
  static String getDefaultCurrency() {
    return 'XOF';
  }
}



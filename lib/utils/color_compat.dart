import 'package:flutter/painting.dart';

extension ColorCompat on Color {
  /// Provide a compatibility method `withValues` that maps to the existing
  /// `withOpacity` behavior. Accept both `opacity` and the older `alpha`
  /// named parameter (treated as a 0..1 opacity value).
  Color withValues({double? opacity, double? alpha}) {
    final op = (opacity ?? alpha ?? 1.0).clamp(0.0, 1.0);
    final alphaInt = (op * 255).round();
    return withAlpha(alphaInt);
  }
}



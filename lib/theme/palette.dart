import 'dart:ui';

/// Colours drawn from African textiles, earth pigments and landscapes.
///
/// Kente cloth (Ghana) gives the gold / green / red / black accents used across
/// the UI; ochre, terracotta and laterite come from the red earth of East Africa.
class AfricanColors {
  AfricanColors._();

  // Kente
  static const kenteGold = Color(0xFFF2B705);
  static const kenteGreen = Color(0xFF1E7B34);
  static const kenteRed = Color(0xFFC0281E);
  static const kenteBlack = Color(0xFF151313);
  static const kenteBlue = Color(0xFF1D4E89);

  // Earth pigments
  static const ochre = Color(0xFFCC7722);
  static const terracotta = Color(0xFFB4532A);
  static const laterite = Color(0xFF9E3B1B);
  static const savannaGold = Color(0xFFE3B448);
  static const sand = Color(0xFFE9C98B);
  static const ebony = Color(0xFF2B1B12);
  static const ivoryCream = Color(0xFFF6EBD9);

  // Maasai shuka / beadwork
  static const shukaRed = Color(0xFFD7263D);
  static const beadBlue = Color(0xFF2E86AB);
  static const beadWhite = Color(0xFFF4F1E8);

  /// Repeating bead sequence used for decorative strips.
  static const beadSequence = [
    shukaRed,
    beadWhite,
    kenteGold,
    beadBlue,
    kenteGreen,
    beadWhite,
  ];
}

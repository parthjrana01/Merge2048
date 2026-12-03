import 'package:material_ui/material_ui.dart';

/// Merge2048's color palette (dark navy board, cool-to-warm tile ramp).
abstract final class AppColors {
  static const background = Color(0xFF0F1222);
  static const board = Color(0xFF1C2038);
  static const emptyCell = Color(0xFF262B48);
  static const panel = Color(0xFF232845);
  static const accent = Color(0xFFF2C14E);
  static const textMuted = Color(0xFF9AA0C3);

  static const _tileColors = <int, Color>{
    2: Color(0xFF3A4170),
    4: Color(0xFF4A5590),
    8: Color(0xFF2E86AB),
    16: Color(0xFF1FA2A0),
    32: Color(0xFF3DBE7A),
    64: Color(0xFF8BC34A),
    128: Color(0xFFF2C14E),
    256: Color(0xFFF29E4C),
    512: Color(0xFFEF6F4C),
    1024: Color(0xFFE84A6F),
    2048: Color(0xFFB83DBA),
  };

  static Color tile(int value) => _tileColors[value] ?? const Color(0xFF7B2FF7);

  /// Dark text on the bright gold/green tiles, white elsewhere.
  static Color tileText(int value) =>
      value == 64 || value == 128 ? const Color(0xFF1C2038) : Colors.white;
}

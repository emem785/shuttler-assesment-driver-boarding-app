import 'package:material_ui/material_ui.dart';

import '../design_system/design_system.dart';

abstract final class AppTheme {
  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: DesignColors.ground,
      colorScheme: ColorScheme.fromSeed(
        seedColor: DesignColors.rust,
        brightness: Brightness.light,
        surface: DesignColors.white,
        onSurface: DesignColors.ink,
      ),
    );
  }
}

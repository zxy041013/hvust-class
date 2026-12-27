import 'package:flutter/material.dart';

/// 6 套内置主题配色（对标 NewClass 的丰富个性化体验，并结合海南海岛特色微调）
enum AppThemePreset {
  orangeCat(
    id: 'orange_cat',
    name: '奶油橘猫',
    subtitle: '温暖柔和的橘猫奶油色调',
    seedColor: Color(0xFFE88743),
    accentColor: Color(0xFFFFB26B),
    emoji: '🐱',
  ),
  mintForest(
    id: 'mint_forest',
    name: '薄荷椰林',
    subtitle: '清新护眼的海南椰风薄荷绿',
    seedColor: Color(0xFF2E9E76),
    accentColor: Color(0xFF66C7A3),
    emoji: '🌴',
  ),
  sakuraCampus(
    id: 'sakura_campus',
    name: '樱花校园',
    subtitle: '轻盈浪漫的浅樱粉调',
    seedColor: Color(0xFFD9658F),
    accentColor: Color(0xFFF39AB9),
    emoji: '🌸',
  ),
  skyBlue(
    id: 'sky_blue',
    name: '江东晴空',
    subtitle: '澄澈干练的蔚蓝海风配色',
    seedColor: Color(0xFF2F7CF6),
    accentColor: Color(0xFF67A8FF),
    emoji: '🌊',
  ),
  taroPurple(
    id: 'taro_purple',
    name: '香芋晚霞',
    subtitle: '温柔治愈的淡雅香芋紫',
    seedColor: Color(0xFF7B61D9),
    accentColor: Color(0xFFA992FA),
    emoji: '🍇',
  ),
  minimalMono(
    id: 'minimal_mono',
    name: '极简黑白',
    subtitle: '克制沉稳的极简石板灰',
    seedColor: Color(0xFF3E4652),
    accentColor: Color(0xFF6E7785),
    emoji: '🖤',
  );

  const AppThemePreset({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.seedColor,
    required this.accentColor,
    required this.emoji,
  });

  final String id;
  final String name;
  final String subtitle;
  final Color seedColor;
  final Color accentColor;
  final String emoji;

  static AppThemePreset fromId(String? id) {
    return AppThemePreset.values.firstWhere(
      (e) => e.id == id,
      orElse: () => AppThemePreset.skyBlue,
    );
  }
}

class AppThemeBuilder {
  static ThemeData build({
    required AppThemePreset preset,
    required Brightness brightness,
  }) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: preset.seedColor,
      brightness: brightness,
      dynamicSchemeVariant: preset == AppThemePreset.minimalMono
          ? DynamicSchemeVariant.monochrome
          : DynamicSchemeVariant.tonalSpot,
    );

    final isDark = brightness == Brightness.dark;
    final scaffoldBg = isDark
        ? Color.alphaBlend(
            colorScheme.primary.withAlpha(10),
            const Color(0xFF101216),
          )
        : Color.alphaBlend(
            colorScheme.primary.withAlpha(10),
            const Color(0xFFF7F8FA),
          );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBg,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: colorScheme.onSurface,
        titleTextStyle: TextStyle(
          color: colorScheme.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        elevation: 0,
        backgroundColor: isDark
            ? const Color(0xFF171A20)
            : Colors.white.withAlpha(245),
        indicatorColor: colorScheme.primaryContainer,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark
            ? Colors.white.withAlpha(14)
            : colorScheme.surfaceContainerHighest.withAlpha(110),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        side: BorderSide.none,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  /// 课程卡片柔和马卡龙配色板（自动适配浅色/深色模式）
  static const List<Color> coursePalette = [
    Color(0xFF3B82F6), // 晴空蓝
    Color(0xFF10B981), // 翡翠绿
    Color(0xFFF59E0B), // 暖阳琥珀
    Color(0xFF8B5CF6), // 丁香紫
    Color(0xFFEC4899), // 樱花粉
    Color(0xFF06B6D4), // 海风青
    Color(0xFFEF4444), // 珊瑚红
    Color(0xFF6366F1), // 靛蓝
    Color(0xFF14B8A6), // 碧海青
    Color(0xFFF97316), // 晚霞橘
  ];

  static Color courseColor(int colorIndex) {
    return coursePalette[colorIndex.abs() % coursePalette.length];
  }
}

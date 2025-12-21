import 'package:flutter/material.dart';

class CategoryIconsColors {
  // Available emoji icons
  static const List<String> icons = [
    // Food & Dining
    '🍽️', '🍕', '🍔', '🍟', '🍕', '🌮', '🍜', '🍱', '🍛', '🍝',
    '🍰', '🍦', '🎂', '☕', '🍺', '🍷', '🥤',

    // Transportation
    '🚗', '🚕', '🚙', '🚌', '🚎', '🏍️', '🚲', '🛴', '✈️', '🚂',
    '🚇', '⛴️', '🚁', '🛸',

    // Shopping
    '🛒', '🛍️', '👕', '👔', '👗', '👠', '👟', '💄', '💍', '📱',
    '💻', '⌚', '🎮', '📷', '🎧',

    // Entertainment
    '🎬', '🎭', '🎪', '🎨', '🎸', '🎹', '🎤', '🎮', '🎯', '🎲',
    '🎰', '🏀', '⚽', '🏈', '🎾', '🏐',

    // Bills & Utilities
    '📄', '💡', '💧', '🔥', '📞', '📡', '🔌', '🏠', '🏢',

    // Healthcare
    '🏥', '💊', '💉', '🩺', '🦷', '👓',

    // Education
    '📚', '📖', '✏️', '🖊️', '📝', '🎓', '🏫', '🎒',

    // Travel
    '✈️', '🏖️', '🗺️', '🧳', '🏨', '🎫', '🗼', '🏰',

    // Work & Business
    '💼', '🏢', '💻', '📊', '📈', '💰', '💸', '💳', '💵', '💴',

    // Gifts & Donations
    '🎁', '🎀', '💝', '❤️', '🤝', '🙏',

    // Others
    '⭐', '🎯', '🔧', '🔨', '⚙️', '🎨', '📦', '🏷️', '✨', '🌟',
  ];

  // Available colors
  static const List<Color> colors = [
    // Primary Colors
    Color(0xFFF44336), // Red
    Color(0xFFE91E63), // Pink
    Color(0xFF9C27B0), // Purple
    Color(0xFF673AB7), // Deep Purple
    Color(0xFF3F51B5), // Indigo
    Color(0xFF2196F3), // Blue
    Color(0xFF03A9F4), // Light Blue
    Color(0xFF00BCD4), // Cyan
    Color(0xFF009688), // Teal
    Color(0xFF4CAF50), // Green
    Color(0xFF8BC34A), // Light Green
    Color(0xFFCDDC39), // Lime
    Color(0xFFFFEB3B), // Yellow
    Color(0xFFFFC107), // Amber
    Color(0xFFFF9800), // Orange
    Color(0xFFFF5722), // Deep Orange
    Color(0xFF795548), // Brown
    Color(0xFF607D8B), // Blue Grey
    Color(0xFF9E9E9E), // Grey
    // Additional Colors
    Color(0xFFFF6B6B), // Light Red
    Color(0xFF4ECDC4), // Turquoise
    Color(0xFF45B7D1), // Sky Blue
    Color(0xFF96CEB4), // Sage
    Color(0xFFFECEA8), // Peach
    Color(0xFFFF6F91), // Rose
    Color(0xFFA8E6CF), // Mint
    Color(0xFFFFD3B6), // Apricot
    Color(0xFFFFAAA5), // Coral
    Color(0xFFFF8B94), // Salmon
  ];

  // Color names for display
  static const Map<int, String> colorNames = {
    0xFFF44336: 'Red',
    0xFFE91E63: 'Pink',
    0xFF9C27B0: 'Purple',
    0xFF673AB7: 'Deep Purple',
    0xFF3F51B5: 'Indigo',
    0xFF2196F3: 'Blue',
    0xFF03A9F4: 'Light Blue',
    0xFF00BCD4: 'Cyan',
    0xFF009688: 'Teal',
    0xFF4CAF50: 'Green',
    0xFF8BC34A: 'Light Green',
    0xFFCDDC39: 'Lime',
    0xFFFFEB3B: 'Yellow',
    0xFFFFC107: 'Amber',
    0xFFFF9800: 'Orange',
    0xFFFF5722: 'Deep Orange',
    0xFF795548: 'Brown',
    0xFF607D8B: 'Blue Grey',
    0xFF9E9E9E: 'Grey',
    0xFFFF6B6B: 'Light Red',
    0xFF4ECDC4: 'Turquoise',
    0xFF45B7D1: 'Sky Blue',
    0xFF96CEB4: 'Sage',
    0xFFFECEA8: 'Peach',
    0xFFFF6F91: 'Rose',
    0xFFA8E6CF: 'Mint',
    0xFFFFD3B6: 'Apricot',
    0xFFFFAAA5: 'Coral',
    0xFFFF8B94: 'Salmon',
  };

  static String getColorName(int colorValue) {
    return colorNames[colorValue] ?? 'Custom';
  }
}

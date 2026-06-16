import 'package:flutter_test/flutter_test.dart';
import 'package:spendwise/theme/app_theme.dart';
import 'package:flutter/material.dart';

void main() {
  group('AppColors Constants', () {
    test('background color is dark', () {
      expect(AppColors.background, const Color(0xFF0f1117));
    });

    test('primary color is purple', () {
      expect(AppColors.primary, const Color(0xFF7c6fcd));
    });

    test('danger color is red', () {
      expect(AppColors.danger, const Color(0xFFf87171));
    });

    test('success color is green', () {
      expect(AppColors.success, const Color(0xFF34d399));
    });
  });

  group('AppTheme Utilities', () {
    test('parseColor converts hex to Color', () {
      final color = AppTheme.parseColor('#f87171');
      expect(color.red, 0xf8);
      expect(color.green, 0x71);
      expect(color.blue, 0x71);
    });

    test('parseColor handles different hex values', () {
      final color = AppTheme.parseColor('#7c6fcd');
      expect(color.red, 0x7c);
      expect(color.green, 0x6f);
      expect(color.blue, 0xcd);
    });

    test('colorToHex converts Color to hex string', () {
      const color = Color(0xFFf87171);
      final hex = AppTheme.colorToHex(color);
      expect(hex, '#f87171');
    });

    test('parseColor and colorToHex roundtrip', () {
      const original = '#7c6fcd';
      final color = AppTheme.parseColor(original);
      final hex = AppTheme.colorToHex(color);
      expect(hex, original);
    });
  });

  group('AppTheme Dark Theme', () {
    test('dark theme is configured', () {
      final theme = AppTheme.darkTheme;
      expect(theme.brightness, Brightness.dark);
    });

    test('dark theme has correct scaffold background', () {
      final theme = AppTheme.darkTheme;
      expect(theme.scaffoldBackgroundColor, AppColors.background);
    });

    test('dark theme has correct primary color', () {
      final theme = AppTheme.darkTheme;
      expect(theme.primaryColor, AppColors.primary);
    });
  });

  group('Security - Color Parsing', () {
    test('parseColor handles valid 6-char hex', () {
      final color = AppTheme.parseColor('#000000');
      expect(color.red, 0);
      expect(color.green, 0);
      expect(color.blue, 0);
    });

    test('parseColor handles white', () {
      final color = AppTheme.parseColor('#ffffff');
      expect(color.red, 255);
      expect(color.green, 255);
      expect(color.blue, 255);
    });
  });
}

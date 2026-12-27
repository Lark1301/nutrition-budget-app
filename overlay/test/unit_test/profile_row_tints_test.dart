import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/user_gender_entity.dart';
import 'package:opennutritracker/features/profile/profile_colors.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  group('profile lower-half row tints (P1-A)', () {
    final rows = <String, ProfileRowTint Function(bool)>{
      'weightHistory': ProfileRowTints.weightHistory,
      'fasting': ProfileRowTints.fasting,
      'water': ProfileRowTints.water,
      'height': ProfileRowTints.height,
      'age': ProfileRowTints.age,
      'gender': ProfileRowTints.gender,
      'recipes': ProfileRowTints.recipes,
      'calorieTaper': ProfileRowTints.calorieTaper,
    };

    test('every icon/background pair clears 3:1 in both themes', () {
      for (final entry in rows.entries) {
        for (final dark in [false, true]) {
          final tint = entry.value(dark);
          expect(
            _contrast(tint.icon, tint.background),
            greaterThanOrEqualTo(3.0),
            reason: '${entry.key} dark=$dark',
          );
        }
      }
    });

    test('gender icon keeps its gender colour and clears 3:1 on the chip', () {
      for (final gender in UserGenderEntity.values) {
        for (final dark in [false, true]) {
          final chip = ProfileRowTints.gender(dark).background;
          expect(
            _contrast(genderIconColor(gender, dark), chip),
            greaterThanOrEqualTo(3.0),
            reason: '$gender dark=$dark',
          );
        }
      }
      // Dark mode is the original pastel, untouched.
      expect(
        genderIconColor(UserGenderEntity.male, true),
        UserGenderEntity.maleColor,
      );
      expect(
        genderIconColor(UserGenderEntity.female, true),
        UserGenderEntity.femaleColor,
      );
    });

    test('lower-half hues stay apart from the upper five and warnings', () {
      double hue(Color c) => HSLColor.fromColor(c).hue;
      final upper = [
        hue(ProfileRowTints.activity(false).icon),
        hue(ProfileRowTints.goal(false).icon),
        hue(ProfileRowTints.weight(false).icon),
        hue(ProfileRowTints.targetWeight(false).icon),
      ];
      for (final entry in rows.entries) {
        if (entry.key == 'gender') continue; // icon is gender-coloured
        final hsl = HSLColor.fromColor(entry.value(false).icon);
        final h = hsl.hue;
        // Not the BMI warning orange/red: that band is highly
        // saturated; cocoa/wine here are muted and darker.
        final warningLike =
            ((h >= 5 && h <= 35) || h >= 340) && hsl.saturation > 0.7;
        expect(warningLike, isFalse, reason: entry.key);
        for (final u in upper) {
          final diff = (h - u).abs();
          expect(
            math.min(diff, 360 - diff),
            greaterThan(12),
            reason: '${entry.key} vs upper hue $u',
          );
        }
      }
    });
  });
}

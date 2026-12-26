import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/presentation/widgets/wheel_selector.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/drag_drop_signal.dart';
import 'package:opennutritracker/features/profile/presentation/widgets/profile_wheel_pickers.dart';
import 'package:opennutritracker/generated/l10n.dart';

void main() {
  group('ThrottledHaptics', () {
    setUp(ThrottledHaptics.reset);

    test('fires once, then throttles inside the interval', () {
      var ticks = 0;
      final start = DateTime(2026, 12, 26, 16);
      expect(
        ThrottledHaptics.tryFire(now: start, action: () => ticks++),
        isTrue,
      );
      expect(
        ThrottledHaptics.tryFire(
          now: start.add(const Duration(milliseconds: 30)),
          action: () => ticks++,
        ),
        isFalse,
      );
      expect(
        ThrottledHaptics.tryFire(
          now: start.add(const Duration(milliseconds: 61)),
          action: () => ticks++,
        ),
        isTrue,
      );
      expect(ticks, 2);
    });
  });

  group('DropLineSignal (line ~1/3 down the zone)', () {
    test('crossing downward signals once, same zone never re-signals', () {
      final signal = DropLineSignal();
      expect(signal.update(0.05), isFalse); // entered at top edge
      expect(signal.update(0.2), isFalse); // above the line
      expect(signal.update(0.4), isTrue); // crossed the line
      expect(signal.signaled, isTrue);
      expect(signal.update(0.9), isFalse);
      expect(signal.update(0.1), isFalse); // crossing back: no re-signal
      expect(signal.update(0.5), isFalse);
    });

    test('crossing upward from below signals once', () {
      final signal = DropLineSignal();
      expect(signal.update(0.95), isFalse); // entered at bottom edge
      expect(signal.update(0.6), isFalse);
      expect(signal.update(0.3), isTrue); // crossed up over the line
      expect(signal.update(0.05), isFalse);
    });

    test('never crossing never signals; reset re-arms for re-entry', () {
      final signal = DropLineSignal();
      expect(signal.update(0.05), isFalse);
      expect(signal.update(0.25), isFalse);
      signal.reset(); // left the zone: leaving itself is silent
      expect(signal.signaled, isFalse);
      expect(signal.update(0.9), isFalse);
      expect(signal.update(0.2), isTrue);
    });
  });

  group('birthday wheels', () {
    test('leap-aware month lengths and day clamping', () {
      expect(daysInMonth(2024, 2), 29);
      expect(daysInMonth(2023, 2), 28);
      expect(daysInMonth(2026, 4), 30);
      // Feb 30 from the wheels clamps to the real month end.
      expect(birthdayFromWheels(2023, 2, 30), DateTime(2023, 2, 28));
      expect(birthdayFromWheels(2024, 2, 30), DateTime(2024, 2, 29));
      expect(birthdayFromWheels(2026, 4, 31), DateTime(2026, 4, 30));
    });

    test('age counts the birthday itself, not the day before', () {
      final birthday = DateTime(1990, 6, 15);
      expect(ageOn(birthday, now: DateTime(2026, 6, 14)), 35);
      expect(ageOn(birthday, now: DateTime(2026, 6, 15)), 36);
      expect(ageOn(birthday, now: DateTime(2026, 12, 26)), 36);
      // Leap-day birthday in a non-leap year.
      expect(
        ageOn(DateTime(2000, 2, 29), now: DateTime(2026, 2, 28)),
        25,
      );
      expect(
        ageOn(DateTime(2000, 2, 29), now: DateTime(2026, 3, 1)),
        26,
      );
    });

    testWidgets('dialog shows full date and age', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: const [S.delegate],
          supportedLocales: S.delegate.supportedLocales,
          home: Scaffold(
            body: BirthdayWheelDialog(
              initialBirthday: DateTime(1990, 6, 15),
            ),
          ),
        ),
      );
      await tester.pump();
      final expectedAge = ageOn(DateTime(1990, 6, 15));
      expect(find.textContaining('1990'), findsWidgets);
      expect(find.textContaining('Age $expectedAge'), findsOneWidget);
    });
  });

  group('WheelOptionSelector', () {
    testWidgets('tapping a visible unit selects it', (tester) async {
      String? chosen;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 160,
                child: WheelOptionSelector<String>(
                  options: const ['g', 'ml', 'l'],
                  labels: const ['g', 'ml', 'l'],
                  selected: 'g',
                  onChanged: (value) => chosen = value,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.text('ml'));
      await tester.pumpAndSettle();
      expect(chosen, 'ml');
    });
  });
}

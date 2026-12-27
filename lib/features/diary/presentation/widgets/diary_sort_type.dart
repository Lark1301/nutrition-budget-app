import 'package:opennutritracker/core/domain/entity/intake_entity.dart';

/// How a meal section should be sorted in the diary day view.
///
/// The default ([timeAdded]) preserves the order intakes were logged in,
/// which matches the rest of the app. The macro-based options sort high to
/// low so the entries driving the day's totals come first — handy when
/// someone is scanning the day and trying to figure out what tipped them
/// over a goal.
enum DiarySortType {
  timeAdded,
  kcal,
  protein,
  carbs,
  fat;

  /// Returns a sorted copy of [intakes] according to this sort type.
  /// Never mutates the source list.
  List<IntakeEntity> apply(List<IntakeEntity> intakes) {
    final copy = List<IntakeEntity>.of(intakes);
    switch (this) {
      case DiarySortType.timeAdded:
        // Order by the entry's own timestamp, not box insertion order.
        // A trash-undo restore and a cross-meal drag both re-log the
        // entry as a fresh row (new insertion position at the end of
        // the meal, possibly below the fold) while keeping its
        // original timestamp; sorting by that timestamp puts it back
        // where it was, so the meal header and the visible entries
        // agree and an undo is visibly an undo (2026-12-26 audit:
        // dinner header 1643 vs visible entries ~1344, the restored
        // ~299 kcal entry sat unseen at the list end). Entries logged
        // normally have increasing timestamps, so this matches the
        // historical insertion order for them. Index tiebreak keeps
        // equal timestamps in insertion order (Dart sort is unstable).
        final indexed = copy.asMap().entries.toList()
          ..sort((a, b) {
            final byTime = a.value.dateTime.compareTo(b.value.dateTime);
            return byTime != 0 ? byTime : a.key.compareTo(b.key);
          });
        return [for (final entry in indexed) entry.value];
      case DiarySortType.kcal:
        copy.sort((a, b) => b.totalKcal.compareTo(a.totalKcal));
        return copy;
      case DiarySortType.protein:
        copy.sort((a, b) => b.totalProteinsGram.compareTo(a.totalProteinsGram));
        return copy;
      case DiarySortType.carbs:
        copy.sort((a, b) => b.totalCarbsGram.compareTo(a.totalCarbsGram));
        return copy;
      case DiarySortType.fat:
        copy.sort((a, b) => b.totalFatsGram.compareTo(a.totalFatsGram));
        return copy;
    }
  }
}

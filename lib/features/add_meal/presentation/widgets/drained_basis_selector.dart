import 'package:flutter/material.dart';
import 'package:opennutritracker/features/add_meal/util/nutrition_label_paste_parser.dart';

/// fix26: shared drained/total basis selector (paste/edit/quick-add).
class DrainedBasisSelector extends StatelessWidget {
  final String name;
  final String? pick;
  final ValueChanged<String> onChanged;
  const DrainedBasisSelector({
    super.key,
    required this.name,
    required this.pick,
    required this.onChanged,
  });
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          identifier: 'drained-basis-selector',
          child: SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'total', label: Text('含液体总重')),
              ButtonSegment(value: 'drained', label: Text('沥干重')),
            ],
            selected: {pick ?? drainedBasisDefault(name)},
            onSelectionChanged: (s) => onChanged(s.first),
          ),
        ),
        Text(
          pick == null
              ? '每100口径为默认假设（可食液体按总重、不可食按沥干），标签明示时请改选。'
              : '每100口径已按你的选择（标签明示优先）。',
        ),
      ],
    );
  }
}

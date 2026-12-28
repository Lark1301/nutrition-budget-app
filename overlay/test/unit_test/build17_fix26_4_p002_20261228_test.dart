// fix26.4 P0-02 only: order-independent drained rescale (single
// source), 490 roundtrip, oil-packed default total, BUILD.
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/utils/app_const.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/drained_basis_selector.dart';
import 'package:opennutritracker/features/add_meal/util/nutrition_label_paste_parser.dart';

void main() {
  test('BUILD stamp fix26.4', () {
    expect(AppConst.buildTag, '20261227-17.fix26.4');
  });

  test('490 roundtrip, ratio typed digit by digit', () {
    final s = DrainedBasisFormState(originBasis: 'total');
    var text = '490';
    // pick drained first, no ratio yet: no rescale
    text = scaleDrainedFieldText(text, s.transition('drained', null));
    expect(text, '490');
    // ratio typed "7" then "70": intermediate must self-correct
    text = scaleDrainedFieldText(text, s.transition('drained', 7));
    text = scaleDrainedFieldText(text, s.transition('drained', 70));
    expect(text, '700');
    // back to total: exactly 490, no second scaling
    text = scaleDrainedFieldText(text, s.transition('total', 70));
    expect(text, '490');
    expect(s.fieldsBasis, 'total');
  });

  test('order irrelevant: ratio first vs pick first', () {
    double run(bool ratioFirst) {
      final s = DrainedBasisFormState(originBasis: 'total');
      var v = 490.0;
      if (ratioFirst) {
        v *= s.transition('total', 70);
        v *= s.transition('drained', 70);
      } else {
        v *= s.transition('drained', null);
        v *= s.transition('drained', 70);
      }
      return v;
    }

    expect(run(true), closeTo(700, 1e-9));
    expect(run(false), closeTo(700, 1e-9));
  });

  test('ratio corrected after rescale re-derives from origin', () {
    final s = DrainedBasisFormState(originBasis: 'drained');
    var v = 700.0;
    v *= s.transition('total', 70);
    expect(v, closeTo(490, 1e-9));
    v *= s.transition('total', 60);
    expect(v, closeTo(420, 1e-9));
    // clearing ratio reverts to origin caliber values
    v *= s.transition('total', null);
    expect(v, closeTo(700, 1e-9));
  });

  test('oil-packed defaults total (edible liquid), brine drained', () {
    expect(drainedBasisDefault('油浸金枪鱼罐头'), 'total');
    expect(drainedBasisDefault('Tuna in oil'), 'total');
    expect(drainedBasisDefault('atún en aceite'), 'total');
    expect(drainedBasisDefault('盐水金枪鱼罐头'), 'drained');
    expect(drainedBasisDefault('油浸金枪鱼（沥干重）'), 'drained');
  });
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/features/add_meal/presentation/screens/paste_nutrition_label_screen.dart';
import 'package:opennutritracker/features/add_meal/util/nutrition_label_paste_parser.dart';

/// AI portion estimate confirmation (audit items 4/9): the estimate
/// is shown plainly as an AI estimate, never auto-filled; only the
/// user's agree tap (or hand typing) puts a value in the portion
/// field, and implausible values get no one-tap agree.
void main() {
  const restaurantJson =
      '{"name":"【估算】炒饭","estimated":true,"items":['
      '{"name":"米饭","grams":200,"gramsRange":[180,220],'
      '"per100":{"energyKcal":130,"protein":2.5}},'
      '{"name":"鸡蛋","grams":100,"gramsRange":[80,120],'
      '"per100":{"energyKcal":160,"protein":13}}]}';

  Future<void> pumpScreen(WidgetTester tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => call.method == 'Clipboard.getData'
          ? <String, dynamic>{'text': ''}
          : null,
    );
    await tester.pumpWidget(
      const MaterialApp(home: PasteNutritionLabelScreen()),
    );
    await tester.pumpAndSettle();
  }

  Future<void> pasteAndParse(WidgetTester tester) async {
    await tester.ensureVisible(find.text('餐厅模式（整盘估算）'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('餐厅模式（整盘估算）'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byWidgetPredicate(
        (w) =>
            w is TextField &&
            (w.decoration?.hintText?.contains('AI 返回的 JSON') ?? false),
      ),
      restaurantJson,
    );
    await tester.ensureVisible(find.textContaining('粘贴并解析（优先解析框内'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('粘贴并解析（优先解析框内'));
    await tester.pumpAndSettle();
  }

  String portionFieldText(WidgetTester tester) {
    final field = tester.widget<TextField>(
      find.byWidgetPredicate(
        (w) =>
            w is TextField &&
            (w.decoration?.labelText?.contains('本次份量') ?? false),
      ),
    );
    return field.controller?.text ?? '';
  }

  Future<void> scrollToPortionField(WidgetTester tester) async {
    await tester.scrollUntilVisible(
      find.textContaining('本次份量'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('restaurant paste: dialog shows estimate, portion not '
      'auto-filled, manual choice leaves it empty', (tester) async {
    await pumpScreen(tester);
    await pasteAndParse(tester);

    expect(find.text('AI 估算份量'), findsOneWidget);
    expect(find.text('约 300g'), findsOneWidget);
    expect(find.textContaining('参考区间 260–340g'), findsOneWidget);
    expect(find.textContaining('米饭 约200g'), findsOneWidget);
    expect(find.textContaining('此为 AI 估算，可能不准'), findsOneWidget);
    expect(find.text('同意填入 300g'), findsOneWidget);
    expect(find.text('手动填写'), findsOneWidget);

    await tester.tap(find.text('手动填写'));
    await tester.pumpAndSettle();
    expect(find.text('AI 估算份量'), findsNothing);

    await scrollToPortionField(tester);
    expect(portionFieldText(tester), isEmpty);
  });

  testWidgets('agree button fills portion and keeps expandable source',
      (tester) async {
    await pumpScreen(tester);
    await pasteAndParse(tester);

    await tester.tap(find.text('同意填入 300g'));
    await tester.pumpAndSettle();
    expect(find.text('AI 估算份量'), findsNothing);

    await scrollToPortionField(tester);
    expect(portionFieldText(tester), '300');
    expect(find.text('份量来源'), findsOneWidget);
    await tester.tap(find.text('份量来源'));
    await tester.pumpAndSettle();
    expect(find.textContaining('份量经 AI 估算、由你确认填入'), findsOneWidget);
    expect(find.textContaining('不进估算合计'), findsOneWidget);
  });

  testWidgets('implausible estimate: no agree button, manual only',
      (tester) async {
    double? result;
    var completed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result = await showAiPortionEstimateDialog(
                  context,
                  const AiPortionEstimate(grams: 5000, unit: 'g'),
                );
                completed = true;
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('约 5000g'), findsOneWidget);
    expect(find.textContaining('超出合理范围'), findsOneWidget);
    expect(find.text('同意填入 5000g'), findsNothing);
    expect(find.text('手动填写'), findsOneWidget);

    await tester.tap(find.text('手动填写'));
    await tester.pumpAndSettle();
    expect(completed, isTrue);
    expect(result, isNull);
  });

  testWidgets('box text parses even when clipboard read hangs '
      '(box-first, clipboard not read)', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      // Never completes: simulates web clipboard permission hang.
      (call) => Completer<Object?>().future,
    );
    await tester.pumpWidget(
      const MaterialApp(home: PasteNutritionLabelScreen()),
    );
    await tester.pump();
    await pasteAndParse(tester);
    expect(find.text('AI 估算份量'), findsOneWidget);
    expect(find.text('同意填入 300g'), findsOneWidget);
  });
}

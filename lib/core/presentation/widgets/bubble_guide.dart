import 'package:flutter/material.dart';
import 'package:opennutritracker/core/l10n/ui_text.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Three-step bubble (coach-mark) guide: add food -> level 1-7
/// budget page -> supplements. Replaces the old light-onboarding
/// dialog as the single first-run guide (2026-12-25 audit §5: never
/// stack two first-run popups). Shown once to a brand-new user with
/// no records, skippable, replayable from Settings.
///
/// Anchors are [GlobalKey]s attached in MainScreen (add FAB, levels
/// nav item). If an anchor is missing/off-screen the bubble falls back
/// to a centred card, so a layout change can never break the guide.
const bubbleGuideSeenKey = 'bubble_guide_seen_v1';

/// The pre-bubble light guide's flag. Anyone who already saw (or
/// skipped) it counts as guided — no second first-run popup.
const legacyLightOnboardingSeenKey = 'light_onboarding_seen';

abstract final class BubbleGuideAnchors {
  static final addFab = GlobalKey(debugLabel: 'bubble-anchor-add-fab');
  static final diaryNav = GlobalKey(debugLabel: 'bubble-anchor-diary-nav');

  /// The 1-7 levels bottom-bar item (step 2). MainScreen still has to
  /// attach this key to that nav item; until it does, step 2 uses the
  /// centred-card fallback instead of highlighting the diary tab,
  /// which the step no longer talks about.
  static final levelsNav = GlobalKey(debugLabel: 'bubble-anchor-levels-nav');
}

/// Pure decision: show the guide only when neither the bubble guide
/// nor the legacy light guide has been seen and the user has no
/// records yet. Replay bypasses this entirely.
bool shouldShowBubbleGuide({
  required bool bubbleSeen,
  required bool legacySeen,
  required bool hasRecords,
}) => !bubbleSeen && !legacySeen && !hasRecords;

/// Replay requests from Settings / Insights. MainScreen listens and
/// shows the guide from step 1 regardless of the seen flags.
abstract final class BubbleGuideReplay {
  static final requests = ValueNotifier<int>(0);
  static void request() => requests.value++;
}

class BubbleGuideStep {
  final GlobalKey anchor;
  final String titleZh;
  final String bodyZh;
  final String titleHant;
  final String bodyHant;
  final String titleEn;
  final String bodyEn;
  final String titleEs;
  final String bodyEs;

  const BubbleGuideStep({
    required this.anchor,
    required this.titleZh,
    required this.bodyZh,
    required this.titleHant,
    required this.bodyHant,
    required this.titleEn,
    required this.bodyEn,
    required this.titleEs,
    required this.bodyEs,
  });
}

List<BubbleGuideStep> bubbleGuideSteps() => [
  BubbleGuideStep(
    anchor: BubbleGuideAnchors.addFab,
    titleZh: '加食物',
    bodyZh:
        '点底部「+」选餐次，搜食物名（中/西/英都可以）、扫条码，'
        '或粘贴标签文本。没秤可用份量参考，估算会自动标注。',
    titleHant: '加食物',
    bodyHant:
        '點底部「+」選餐次，搜食物名（中/西/英都可以）、掃條碼，'
        '或貼上標籤文本。沒秤可用份量參考，估算會自動標註。',
    titleEn: 'Add food',
    bodyEn:
        'Tap the + button, pick a meal, then search by name, scan a '
        'barcode, or paste label text. Portion references work without '
        'a scale and are labelled as estimates.',
    titleEs: 'Añadir comida',
    bodyEs:
        'Toca +, elige una comida y busca por nombre, escanea un '
        'código de barras o pega el texto de la etiqueta. Sin báscula, '
        'usa las referencias de ración; se marcan como estimaciones.',
  ),
  BubbleGuideStep(
    anchor: BubbleGuideAnchors.levelsNav,
    titleZh: '看守线条',
    bodyZh:
        '点底部「守线」看累计摄入的七级把关：实测与估算分开显示，'
        '点任意一行可看来源和计算说明。',
    titleHant: '看守線條',
    bodyHant:
        '點底部「守線」看累計攝入的七級把關：實測與估算分開顯示，'
        '點任意一行可看來源和計算說明。',
    titleEn: 'Limits bars',
    bodyEn:
        'Tap Limits in the bottom bar for the 7 priority tiers of '
        'cumulative intake. Measured and estimated amounts are shown separately; '
        'tap a row for its source and calculation notes.',
    titleEs: 'Barras de límites',
    bodyEs:
        'Toca Límites en la barra inferior para ver los 7 niveles de '
        'prioridad de la ingesta acumulada. Medido y estimado van por '
        'separado; toca una fila para ver su origen y el cálculo.',
  ),
  BubbleGuideStep(
    anchor: BubbleGuideAnchors.addFab,
    titleZh: '记补剂',
    bodyZh:
        '补剂也在「+」里：选「补剂」餐次再搜名称，'
        '补剂与食物分开统计，不会混进食物端。',
    titleHant: '記補劑',
    bodyHant:
        '補劑也在「+」裡：選「補劑」餐次再搜名稱，'
        '補劑與食物分開統計，不會混進食物端。',
    titleEn: 'Log supplements',
    bodyEn:
        'Supplements live under + too: choose the supplement meal type. '
        'They are counted separately from food.',
    titleEs: 'Registrar suplementos',
    bodyEs:
        'Los suplementos también están en +: elige el tipo suplemento. '
        'Se cuentan por separado de la comida.',
  ),
];

/// Marks the guide seen (best effort; failure only means it may show
/// once more, never a blocked launch).
Future<void> markBubbleGuideSeen() async {
  try {
    final prefs = await SharedPreferences.getInstance().timeout(
      const Duration(seconds: 3),
    );
    await prefs.setBool(bubbleGuideSeenKey, true);
  } catch (_) {}
}

/// The overlay itself. [onDone] fires on finish or skip.
class BubbleGuideOverlay extends StatefulWidget {
  final VoidCallback onDone;

  const BubbleGuideOverlay({super.key, required this.onDone});

  @override
  State<BubbleGuideOverlay> createState() => _BubbleGuideOverlayState();
}

class _BubbleGuideOverlayState extends State<BubbleGuideOverlay> {
  int _step = 0;
  late final List<BubbleGuideStep> _steps;

  @override
  void initState() {
    super.initState();
    _steps = bubbleGuideSteps();
  }

  void _next() {
    if (_step >= _steps.length - 1) {
      widget.onDone();
    } else {
      setState(() => _step++);
    }
  }

  /// Anchor rect in this overlay's coordinates, or null when the
  /// anchor is not laid out (guide then centres its card).
  Rect? _anchorRect(BuildContext context) {
    final anchorContext = _steps[_step].anchor.currentContext;
    if (anchorContext == null) return null;
    final box = anchorContext.findRenderObject();
    final overlayBox = context.findRenderObject();
    if (box is! RenderBox || overlayBox is! RenderBox || !box.hasSize) {
      return null;
    }
    final topLeft = box.localToGlobal(Offset.zero, ancestor: overlayBox);
    return topLeft & box.size;
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final localeCode = locale.languageCode;
    final isZh = localeCode == 'zh';
    final isHant = uiIsTraditionalChinese(locale);
    final isEs = localeCode == 'es';
    final theme = Theme.of(context);
    final step = _steps[_step];
    final isLast = _step == _steps.length - 1;
    return LayoutBuilder(
      builder: (context, constraints) {
        final anchor = _anchorRect(context);
        const cardWidth = 300.0;
        final maxLeft = (constraints.maxWidth - cardWidth - 16).clamp(
          16.0,
          double.infinity,
        );
        // Bubble sits above its anchor (both anchors are bottom-bar
        // controls); without an anchor it centres.
        final left = anchor == null
            ? (constraints.maxWidth - cardWidth) / 2
            : (anchor.center.dx - cardWidth / 2).clamp(16.0, maxLeft);
        final bottom = anchor == null
            ? null
            : (constraints.maxHeight - anchor.top + 14).clamp(
                16.0,
                constraints.maxHeight - 120,
              );
        return Stack(
          children: [
            Positioned.fill(
              child: Semantics(
                identifier: 'bubble-guide-scrim',
                child: GestureDetector(
                  onTap: _next,
                  child: Container(
                    color: theme.colorScheme.scrim.withValues(alpha: 0.45),
                  ),
                ),
              ),
            ),
            if (anchor != null)
              Positioned(
                left: anchor.left - 6,
                top: anchor.top - 6,
                width: anchor.width + 12,
                height: anchor.height + 12,
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: theme.colorScheme.primary,
                        width: 2.5,
                      ),
                    ),
                  ),
                ),
              ),
            Positioned(
              left: left,
              bottom: bottom,
              top: anchor == null ? constraints.maxHeight / 3 : null,
              width: cardWidth,
              child: Card(
                elevation: 8,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              isHant
                                  ? step.titleHant
                                  : (isZh
                                        ? step.titleZh
                                        : (isEs ? step.titleEs : step.titleEn)),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            '${_step + 1}/${_steps.length}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        isHant
                            ? step.bodyHant
                            : (isZh
                                  ? step.bodyZh
                                  : (isEs ? step.bodyEs : step.bodyEn)),
                        style: theme.textTheme.bodyMedium,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Semantics(
                            identifier: 'bubble-guide-skip',
                            child: TextButton(
                              onPressed: widget.onDone,
                              child: Text(
                                isHant
                                    ? '跳過'
                                    : (isZh
                                          ? '跳过'
                                          : (isEs ? 'Saltar' : 'Skip')),
                              ),
                            ),
                          ),
                          Semantics(
                            identifier: 'bubble-guide-next',
                            child: FilledButton(
                              onPressed: _next,
                              child: Text(
                                isLast
                                    ? (isHant
                                          ? '開始記錄'
                                          : (isZh
                                                ? '开始记录'
                                                : (isEs
                                                      ? 'Empezar'
                                                      : 'Start logging')))
                                    : (isHant
                                          ? '下一步'
                                          : (isZh
                                                ? '下一步'
                                                : (isEs
                                                      ? 'Siguiente'
                                                      : 'Next'))),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

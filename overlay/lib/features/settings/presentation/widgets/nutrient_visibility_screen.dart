import 'package:flutter/material.dart';
import 'package:opennutritracker/core/l10n/ui_text.dart';
import 'package:opennutritracker/core/domain/entity/config_entity.dart';
import 'package:opennutritracker/core/domain/usecase/add_config_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_config_usecase.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/core/utils/reload_diary_and_trends.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/daily_nutrient_panel.dart';
import 'package:opennutritracker/generated/l10n.dart';

/// A small sub-screen inside Settings → Nutrients that lets the user pick
/// which nutrients should appear on the daily nutrient panel. State is
/// persisted on [ConfigEntity.nutrientPanelVisibility]; any nutrient not
/// present in the map defaults to visible (so users who never visit this
/// screen see every nutrient, which matches the panel's pre-toggle
/// behaviour).
class NutrientVisibilityScreen extends StatefulWidget {
  const NutrientVisibilityScreen({super.key});

  @override
  State<NutrientVisibilityScreen> createState() =>
      _NutrientVisibilityScreenState();
}

class _NutrientVisibilityScreenState extends State<NutrientVisibilityScreen> {
  Map<String, bool> _visibility = <String, bool>{};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadVisibility();
  }

  Future<void> _loadVisibility() async {
    final config = await locator<GetConfigUsecase>().getConfig();
    if (!mounted) return;
    setState(() {
      _visibility = Map<String, bool>.from(config.nutrientPanelVisibility);
      _loading = false;
    });
  }

  Future<void> _toggle(String key, bool visible) async {
    setState(() => _visibility[key] = visible);
    await locator<AddConfigUsecase>().setConfigNutrientPanelVisibility(
      _visibility,
    );
    // The Diary panel reads the map when it is rebuilt, which reloading the
    // open day does.
    reloadDiaryAndTrends();
  }

  String _labelFor(BuildContext context, String key) {
    final s = S.of(context);
    switch (key) {
      case NutrientPanelKeys.fiber:
        return s.fiberLabel;
      case NutrientPanelKeys.sodium:
        return s.sodiumLabel;
      case NutrientPanelKeys.saturatedFat:
        return s.saturatedFatLabel;
      case NutrientPanelKeys.sugar:
        return s.sugarLabel;
      case NutrientPanelKeys.calcium:
        return s.calciumLabel;
      case NutrientPanelKeys.iron:
        return s.ironLabel;
      case NutrientPanelKeys.potassium:
        return s.potassiumLabel;
      case NutrientPanelKeys.vitaminD:
        return s.vitaminDLabel;
      case NutrientPanelKeys.vitaminB12:
        return s.vitaminB12Label;
      case NutrientPanelKeys.magnesium:
        return s.magnesiumLabel;
      default:
        return key;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.settingsNutrientsLabel)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  child: Text(
                    s.settingsNutrientsHelp,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                // 供查看 vs 参与判定 (Astra E-9): visibility and
                // soft references must not read as judgement
                // switches. State the default and what toggling
                // does and does not change.
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  child: Text(
                    uiText(
                      Localizations.localeOf(context),
                      zh: '默认全部显示。这里的开关只决定日记面板是否显示该行（供查看），不改变守线判定：关掉一行不会让超限消失，打开也不会新增判定。标「软参考」的行（如补剂维C、胆碱、磷）只供查看参考量与进度，不参与超限判定；参与判定的是官方上限/安全水平行。唯一例外：真超上限的行即使关掉也会被顶回显示，以免漏看。',
                      hant:
                          '預設全部顯示。這裡的開關只決定日記面板是否顯示該行（供查看），不改變守線判定：關掉一行不會讓超限消失，打開也不會新增判定。標「軟參考」的行（如補劑維C、膽鹼、磷）只供查看參考量與進度，不參與超限判定；參與判定的是官方上限/安全水平行。唯一例外：真超上限的行即使關掉也會被頂回顯示，以免漏看。',
                      es: 'Por defecto se muestra todo. Estos interruptores solo deciden si la fila se ve en el diario; no cambian el juicio de límites. Las filas de «referencia blanda» (vitamina C de suplementos, colina, fósforo) son solo para consultar, no participan en el juicio. Excepción: una fila realmente sobre el límite se muestra aunque esté apagada.',
                      en: 'Everything shows by default. These switches only decide whether a row appears on the diary panel (for viewing); they do not change limit judgement. Rows marked soft reference (supplement vitamin C, choline, phosphorus) are view-only and never judge excess. One exception: a row truly over its limit is shown even if switched off.',
                    ),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                for (final key in NutrientPanelKeys.all)
                  Semantics(
                    identifier: 'nutrient-visibility-$key',
                    child: CheckboxListTile(
                      title: Text(_labelFor(context, key)),
                      value: _visibility[key] ?? true,
                      onChanged: (value) => _toggle(key, value ?? true),
                    ),
                  ),
              ],
            ),
    );
  }
}

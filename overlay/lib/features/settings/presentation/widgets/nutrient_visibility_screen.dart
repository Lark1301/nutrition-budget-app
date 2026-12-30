import 'package:flutter/material.dart';
import 'package:opennutritracker/core/l10n/ui_text.dart';
import 'package:opennutritracker/core/domain/entity/config_entity.dart';
import 'package:opennutritracker/core/domain/usecase/add_config_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_config_usecase.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/core/utils/reload_diary_and_trends.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/daily_nutrient_panel.dart';
import 'package:opennutritracker/features/settings/domain/soft_reference_toggle.dart';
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
  bool _softReferenceOn = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadVisibility();
  }

  Future<void> _loadVisibility() async {
    final config = await locator<GetConfigUsecase>().getConfig();
    final softOn = await loadSoftReferenceJudgement();
    if (!mounted) return;
    setState(() {
      _visibility = Map<String, bool>.from(config.nutrientPanelVisibility);
      _softReferenceOn = softOn;
      _loading = false;
    });
  }

  Future<void> _toggle(String key, bool visible) async {
    setState(() => _visibility[key] = visible);
    try {
      await locator<AddConfigUsecase>().setConfigNutrientPanelVisibility(
        _visibility,
      );
    } catch (_) {
      // fix26.57 (row31 R049): a failed save must not leave the
      // switch showing a state that was never stored.
      if (!mounted) return;
      setState(() => _visibility[key] = !visible);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            uiText(
              Localizations.localeOf(context),
              zh: '保存失败，显示设置未更改',
              hant: '儲存失敗，顯示設定未更改',
              es: 'No se pudo guardar; sin cambios',
              en: 'Save failed; visibility unchanged',
            ),
          ),
        ),
      );
      return;
    }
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
                      zh: '默认全部显示。这里的开关只决定日记面板是否显示该行（供查看），不改变守线判定：关掉一行不会让超限消失，打开也不会新增判定。标「软参考」的行（补剂维C、胆碱、磷，EFSA未设UL、外部IOM参考）默认关：只供查看参考量与进度，不参与超限判定；打开下方「软参考判定」开关后才按软上限判定并标注机构/人群/周期（仍非EFSA硬上限）。参与判定的是官方上限/安全水平行。唯一例外：真超上限的行即使关掉也会被顶回显示，以免漏看。',
                      hant:
                          '預設全部顯示。這裡的開關只決定日記面板是否顯示該行（供查看），不改變守線判定：關掉一行不會讓超限消失，打開也不會新增判定。標「軟參考」的行（補劑維C、膽鹼、磷，EFSA未設UL、外部IOM參考）預設關：只供查看參考量與進度，不參與超限判定；打開下方「軟參考判定」開關後才按軟上限判定並標註機構/人群/週期（仍非EFSA硬上限）。參與判定的是官方上限/安全水平行。唯一例外：真超上限的行即使關掉也會被頂回顯示，以免漏看。',
                      es: 'Por defecto se muestra todo. Estos interruptores solo deciden si la fila se ve en el diario; no cambian el juicio de límites. Las filas de «referencia blanda» (vitamina C de suplementos, colina, fósforo; sin UL de EFSA, referencia externa IOM) están desactivadas por defecto: solo para consultar, sin juicio. Activa el interruptor de abajo para juzgarlas como límite blando con institución/población/periodo (nunca límite duro EFSA). Excepción: una fila realmente sobre el límite se muestra aunque esté apagada.',
                      en: 'Everything shows by default. These switches only decide whether a row appears on the diary panel (for viewing); they do not change limit judgement. Soft-reference rows (supplement vitamin C, choline, phosphorus; no EFSA UL, external IOM reference) are off by default: view-only, never judging excess. Turn on the soft-reference judgement switch below to judge them as soft caps labelled with institution/population/period (never EFSA hard limits). One exception: a row truly over its limit is shown even if switched off.',
                    ),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                Semantics(
                  identifier: 'soft-reference-judgement-switch',
                  child: SwitchListTile(
                    title: Text(
                      uiText(
                        Localizations.localeOf(context),
                        zh: '软参考判定（补剂维C/胆碱/磷）',
                        hant: '軟參考判定（補劑維C/膽鹼/磷）',
                        es: 'Juicio de referencia blanda (vit. C/colina/fósforo)',
                        en: 'Soft-reference judgement (vit. C/choline/phosphorus)',
                      ),
                    ),
                    subtitle: Text(
                      uiText(
                        Localizations.localeOf(context),
                        zh: '默认关。关：只看参考量与进度，不判定、不警告。开：按IOM软上限判定（维C 2000mg/日、胆碱3500mg/日、磷4000mg/日，均为19+岁全来源），行内标注机构人群周期，非EFSA硬上限。',
                        hant:
                            '預設關。關：只看參考量與進度，不判定、不警告。開：按IOM軟上限判定（維C 2000mg/日、膽鹼3500mg/日、磷4000mg/日，均為19+歲全來源），行內標註機構人群週期，非EFSA硬上限。',
                        es: 'Desactivado por defecto. Apagado: solo consulta, sin juicio ni avisos. Encendido: juicio con límites blandos IOM (vit. C 2000 mg/día, colina 3500 mg/día, fósforo 4000 mg/día, 19+ años, todas las fuentes), con institución/población/periodo en la fila; no es límite duro EFSA.',
                        en: 'Off by default. Off: view amount/progress only, no judgement or warnings. On: judged against IOM soft caps (vitamin C 2000 mg/day, choline 3500 mg/day, phosphorus 4000 mg/day, age 19+, all sources), labelled with institution/population/period; never an EFSA hard limit.',
                      ),
                    ),
                    value: _softReferenceOn,
                    onChanged: (value) async {
                      setState(() => _softReferenceOn = value);
                      final ok = await saveSoftReferenceJudgement(value);
                      if (!mounted) return;
                      if (!ok) {
                        setState(() => _softReferenceOn = !value);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              uiText(
                                Localizations.localeOf(context),
                                zh: '保存失败，软参考判定未更改',
                                hant: '儲存失敗，軟參考判定未更改',
                                es: 'No se pudo guardar; sin cambios',
                                en: 'Save failed; soft-reference judgement unchanged',
                              ),
                            ),
                          ),
                        );
                        return;
                      }
                      reloadDiaryAndTrends();
                    },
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

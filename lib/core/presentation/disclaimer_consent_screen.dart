import 'package:flutter/material.dart';
import 'package:opennutritracker/core/l10n/ui_text.dart';
import 'package:opennutritracker/core/utils/safe_url_launcher.dart';
import 'package:opennutritracker/core/utils/url_const.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

/// First-launch disclaimer + consent (GY 2026-12-26 batch B). No
/// account, no registration: one checkbox, stored locally in
/// SharedPreferences (not Hive — no storage-structure change).
///
/// Fail-open by design: if the consent flag cannot be read (plugin
/// error, timeout), the app proceeds as before rather than trapping
/// the user on a white/blocked launch. Existing users (profile
/// already created before this screen existed) are not interrupted —
/// per the 2026-12-25 conflict audit §2 they count as already
/// informed and the flag is seeded silently.
const disclaimerConsentKey = 'disclaimer_consent_v1';

enum DisclaimerConsentDecision {
  /// Show the consent screen before entering the app.
  show,

  /// Proceed without showing (already agreed, or read failed).
  pass,

  /// Proceed and seed the flag (pre-existing user).
  passAndMark,
}

DisclaimerConsentDecision resolveDisclaimerConsent({
  required bool? stored,
  required bool userInitialized,
  bool readFailed = false,
}) {
  if (readFailed) return DisclaimerConsentDecision.pass;
  if (stored == true) return DisclaimerConsentDecision.pass;
  if (userInitialized) return DisclaimerConsentDecision.passAndMark;
  return DisclaimerConsentDecision.show;
}

Future<DisclaimerConsentDecision> checkDisclaimerConsent({
  required bool userInitialized,
}) async {
  try {
    final prefs = await SharedPreferences.getInstance().timeout(
      const Duration(seconds: 3),
    );
    final decision = resolveDisclaimerConsent(
      stored: prefs.getBool(disclaimerConsentKey),
      userInitialized: userInitialized,
    );
    if (decision == DisclaimerConsentDecision.passAndMark) {
      // Best effort; a failed seed just re-runs this check next launch.
      await prefs.setBool(disclaimerConsentKey, true);
    }
    return decision;
  } catch (_) {
    // Never block launch on a preference read.
    return DisclaimerConsentDecision.pass;
  }
}

class DisclaimerConsentScreen extends StatefulWidget {
  /// Named route to enter after agreeing (onboarding for a new user).
  final String nextRoute;

  const DisclaimerConsentScreen({super.key, required this.nextRoute});

  @override
  State<DisclaimerConsentScreen> createState() =>
      _DisclaimerConsentScreenState();
}

class _DisclaimerConsentScreenState extends State<DisclaimerConsentScreen> {
  bool _agreed = false;
  bool _saving = false;

  Future<void> _onAgree() async {
    if (!_agreed || _saving) return;
    setState(() => _saving = true);
    try {
      final prefs = await SharedPreferences.getInstance().timeout(
        const Duration(seconds: 3),
      );
      await prefs.setBool(disclaimerConsentKey, true);
    } catch (_) {
      // Proceed anyway: a storage hiccup must not lock the user out.
      // Worst case the screen shows again next launch.
    }
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(widget.nextRoute);
  }

  void _onDecline(Locale locale) {
    showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(
          uiText(
            locale,
            zh: '需要同意才能使用',
            hant: '需要同意才能使用',
            es: 'Se requiere tu consentimiento',
            en: 'Consent required',
          ),
        ),
        content: Text(
          uiText(
            locale,
            zh: '不同意上述说明就无法进入应用。你可以关闭应用，或勾选同意后继续。',
            hant: '不同意上述說明就無法進入應用。你可以關閉應用，或勾選同意後繼續。',
            es: 'Sin aceptar las notas anteriores no se puede usar la app. Puedes cerrar la app o marcar la casilla para continuar.',
            en: 'Without agreeing to the notes above the app cannot be used. You can close the app, or tick the box to continue.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: Text(
              uiText(locale, zh: '知道了', hant: '知道了', es: 'Entendido', en: 'OK'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final isZh = locale.languageCode == 'zh';
    final isEs = locale.languageCode == 'es';
    final theme = Theme.of(context);
    final points = isEs
        ? const [
            (
              'No es consejo médico',
              'Esta app solo registra la nutrición y muestra referencias de límites de ingesta. No diagnostica, trata ni aconseja sobre medicación. Si tienes una enfermedad, estás embarazada o en lactancia, o tomas medicación, consulta primero a un médico o dietista registrado.',
            ),
            (
              'Algunos números son estimaciones',
              'Los datos de alimentos vienen de bases públicas y etiquetas. Los nutrientes sin valor de referencia oficial quedan en blanco y los valores derivados se marcan como estimaciones, nunca mezclados con totales medidos. Los límites son rangos de referencia, no prescripciones.',
            ),
            (
              'Tus registros, tu responsabilidad',
              'Comprueba los alimentos, porciones y suplementos que registras; los errores cambian los juicios de límites. Los datos viven solo en este dispositivo, sin cuenta: exporta una copia en Ajustes antes de cambiar de teléfono.',
            ),
          ]
        : isZh
        ? const [
            (
              '不是医疗建议',
              '本应用只做营养记录与摄入参考，不提供诊断、治疗或用药建议。'
                  '有疾病、孕期、哺乳期或正在服药时，请先咨询医生或注册营养师。',
            ),
            (
              '数字有估算成分',
              '食物数据来自公开数据库与标签；没有官方参考值的营养素会留空，'
                  '推算值会单独标注为「估算」，不与实测混算。守线数字是参考范围，'
                  '不是必须精确达成的处方。',
            ),
            (
              '记录由你负责',
              '请核对自己录入的食物、份量与补剂；录错或漏记会影响守线判定。'
                  '数据只存在本机，没有账号，换手机前请先在设置里导出备份。',
            ),
          ]
        : const [
            (
              'Not medical advice',
              'This app records nutrition and shows intake-limit references only. '
                  'It does not diagnose, treat, or advise on medication. '
                  'If you have a medical condition, are pregnant or '
                  'breastfeeding, or take medication, consult a doctor or '
                  'registered dietitian first.',
            ),
            (
              'Some numbers are estimates',
              'Food data comes from public databases and labels. Nutrients '
                  'without an official reference value are left blank, and '
                  'derived values are labelled as estimates, never mixed '
                  'into measured totals. Limits are reference ranges, not '
                  'prescriptions.',
            ),
            (
              'Your records, your responsibility',
              'Please check the foods, portions, and supplements you log; '
                  'errors change the limit verdicts. Data lives only on '
                  'this device with no account — export a backup in '
                  'Settings before changing phones.',
            ),
          ];
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                uiText(
                  locale,
                  zh: '使用前请先了解',
                  hant: '使用前請先了解',
                  es: 'Antes de empezar',
                  en: 'Before you start',
                ),
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView(
                  children: [
                    for (final (title, body) in points) ...[
                      Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(body, style: theme.textTheme.bodyMedium),
                      const SizedBox(height: 16),
                    ],
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Semantics(
                        identifier: 'consent-privacy-link',
                        child: TextButton.icon(
                          icon: const Icon(Icons.policy_rounded, size: 18),
                          label: Text(
                            uiText(
                              locale,
                              zh: '隐私政策',
                              hant: '隱私政策',
                              es: 'Política de privacidad',
                              en: 'Privacy policy',
                            ),
                          ),
                          onPressed: () => tryLaunchExternalUrl(
                            URLConst.privacyPolicyFor(
                              Localizations.localeOf(context).languageCode,
                            ),
                            mode: LaunchMode.externalApplication,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Semantics(
                identifier: 'consent-checkbox',
                child: CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _agreed,
                  onChanged: (v) => setState(() => _agreed = v ?? false),
                  title: Text(
                    uiText(
                      locale,
                      zh: '我已阅读并同意以上说明',
                      hant: '我已閱讀並同意以上說明',
                      es: 'He leído y acepto las notas anteriores',
                      en: 'I have read and agree to the notes above',
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Semantics(
                identifier: 'consent-agree',
                child: FilledButton(
                  onPressed: _agreed && !_saving ? _onAgree : null,
                  child: Text(
                    uiText(
                      locale,
                      zh: '同意并继续',
                      hant: '同意並繼續',
                      es: 'Aceptar y continuar',
                      en: 'Agree and continue',
                    ),
                  ),
                ),
              ),
              Semantics(
                identifier: 'consent-decline',
                child: TextButton(
                  onPressed: () => _onDecline(locale),
                  child: Text(
                    uiText(
                      locale,
                      zh: '不同意',
                      hant: '不同意',
                      es: 'No acepto',
                      en: 'I do not agree',
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

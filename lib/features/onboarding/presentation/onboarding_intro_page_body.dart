import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:opennutritracker/core/l10n/ui_text.dart';
import 'package:opennutritracker/core/domain/entity/user_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_gender_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_pal_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_weight_goal_entity.dart';
import 'package:opennutritracker/core/presentation/sources_screen.dart';
import 'package:opennutritracker/core/presentation/widgets/caliber_fold.dart';
import 'package:opennutritracker/core/presentation/widgets/app_banner_version.dart';
import 'package:opennutritracker/core/utils/app_const.dart';
import 'package:opennutritracker/core/utils/demo/demo_seeder.dart';
import 'package:opennutritracker/core/utils/navigation_options.dart';
import 'package:opennutritracker/core/utils/url_const.dart';
import 'package:opennutritracker/features/profile/presentation/utils/profile_switch_coordinator.dart';
import 'package:opennutritracker/generated/l10n.dart';
import 'package:opennutritracker/core/utils/safe_url_launcher.dart';

class OnboardingIntroPageBody extends StatefulWidget {
  const OnboardingIntroPageBody({
    super.key,
    required this.setPageContent,
    this.initialAcceptedPolicy = false,
    this.initialAcceptedDataCollection = false,
  });

  final Function(bool active, bool acceptedDataCollection) setPageContent;
  final bool initialAcceptedPolicy;
  final bool initialAcceptedDataCollection;

  @override
  State<OnboardingIntroPageBody> createState() =>
      _OnboardingIntroPageBodyState();
}

class _OnboardingIntroPageBodyState extends State<OnboardingIntroPageBody> {
  late bool _acceptedPolicy = widget.initialAcceptedPolicy;
  late bool _acceptedDataCollection = widget.initialAcceptedDataCollection;
  bool _seedingDemo = false;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: AppConst.getVersionNumber(),
      builder: (BuildContext context, AsyncSnapshot<dynamic> snapshot) {
        if (snapshot.hasData) {
          // Scroll so the demo CTA + checkboxes still fit on shorter
          // viewports (e.g. the 800×600 surface used by widget tests).
          return SingleChildScrollView(
            child: Column(
              children: [
                AppBannerVersion(versionNumber: snapshot.requireData),
                const SizedBox(height: 16.0),
                // fix26.77: background prose folds behind the shared
                // CaliberFold, original verbatim; consent checkboxes
                // and demo disclaimer below stay visible (U3 surface).
                Align(
                  alignment: Alignment.center,
                  child: CaliberFold(
                    semanticsId: 'onboarding-intro-fold',
                    child: Column(
                      children: [
                        Text(
                          S.of(context).appDescription,
                          style: Theme.of(context).textTheme.bodyLarge,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16.0),
                        Text(
                          S.of(context).onboardingIntroDescription,
                          style: Theme.of(context).textTheme.bodyLarge,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16.0),
                // Policy first: both Start (footer) and Try Demo require it.
                ListTile(
                  onTap: () => _togglePolicy(),
                  title: Text.rich(
                    textAlign: TextAlign.center,
                    TextSpan(
                      text: S.of(context).readLabel,
                      style: Theme.of(context).textTheme.bodySmall,
                      children: [
                        TextSpan(
                          text: ' ${S.of(context).privacyPolicyLabel}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                decoration: TextDecoration.underline,
                              ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () {
                              _launchUrl();
                            },
                        ),
                      ],
                    ),
                  ),
                  leading: Semantics(
                    identifier: 'onboarding-checkbox-privacy',
                    child: Checkbox(
                      value: _acceptedPolicy,
                      onChanged: (value) {
                        if (value != null) {
                          _togglePolicy();
                        }
                      },
                    ),
                  ),
                ),
                ListTile(
                  onTap: () => _toggleDataCollection(),
                  title: Text(
                    S.of(context).dataCollectionLabel,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  leading: Semantics(
                    identifier: 'onboarding-checkbox-data',
                    child: Checkbox(
                      value: _acceptedDataCollection,
                      onChanged: (value) => _toggleDataCollection(),
                    ),
                  ),
                ),
                const SizedBox(height: 16.0),
                Semantics(
                  identifier: 'onboarding-try-demo',
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      // Stays tappable without the policy so the tap can
                      // explain itself; only the in-flight seed truly
                      // disables it.
                      onPressed: _seedingDemo
                          ? null
                          : (_acceptedPolicy ? _tryDemo : _policyRequired),
                      style: _acceptedPolicy
                          ? null
                          : OutlinedButton.styleFrom(
                              foregroundColor: Theme.of(
                                context,
                              ).colorScheme.onSurface.withValues(alpha: 0.38),
                            ),
                      icon: _seedingDemo
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.visibility_outlined),
                      label: Text(S.of(context).onboardingTryDemoLabel),
                    ),
                  ),
                ),
                const SizedBox(height: 4.0),
                Text(
                  // fix26: accepted -> drop the accept-policy tail.
                  _acceptedPolicy
                      ? S.of(context).onboardingTryDemoSubtitle.split('。').first
                      : S.of(context).onboardingTryDemoSubtitle,
                  style: Theme.of(context).textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4.0),
                Text(
                  S.of(context).onboardingTryDemoDisclaimer,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8.0),
                TextButton.icon(
                  onPressed: () => _openSources(context),
                  icon: const Icon(Icons.menu_book_outlined),
                  label: Text(S.of(context).onboardingIntroSourcesLinkLabel),
                ),
              ],
            ),
          );
        } else {
          return const SizedBox();
        }
      },
    );
  }

  void _togglePolicy() {
    if (!_acceptedPolicy) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
    }
    setState(() {
      _acceptedPolicy = !_acceptedPolicy;
      widget.setPageContent(_acceptedPolicy, _acceptedDataCollection);
    });
  }

  void _toggleDataCollection() {
    setState(() {
      _acceptedDataCollection = !_acceptedDataCollection;
      widget.setPageContent(_acceptedPolicy, _acceptedDataCollection);
    });
  }

  void _openSources(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const SourcesScreen()));
  }

  /// Says why the demo is unavailable instead of letting the tap fall on the
  /// floor. The subtitle under the button already states the requirement;
  /// this is for the user who tapped anyway.
  void _policyRequired() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(S.of(context).onboardingBlockedDemoPolicySnack)),
      );
  }

  /// Seeds the active profile with sample data and jumps straight to Home.
  /// Requires the privacy-policy checkbox (same bar as Start) so demo entry
  /// still records legal acceptance; anonymous crash reporting stays off
  /// unless the user opts in later from Settings (and is locked while demo
  /// data is active). Data-collection checkbox is intentionally independent.
  Future<void> _tryDemo() async {
    if (!_acceptedPolicy) return;
    // fix25 (GY ruling): demo is not exempt — real birthday,
    // height and weight are mandatory before seeding.
    final realUser = await _collectRealProfile();
    if (realUser == null || !mounted) return;
    setState(() => _seedingDemo = true);
    try {
      await seedDemoData(DemoSeedOptions.onboarding, realUser: realUser);
      if (!mounted) return;
      // The screen-persistent tab BLoCs were created before the demo profile
      // existed (or hold another profile's data). Refresh them against the
      // freshly seeded active profile before landing on the main screen —
      // same as the normal onboarding start path (onboarding_screen.dart).
      ProfileSwitchCoordinator.reloadTabBlocs();
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(NavigationOptions.mainRoute, (route) => false);
    } catch (e) {
      if (!mounted) return;
      setState(() => _seedingDemo = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(S.of(context).onboardingTryDemoError)),
      );
    }
  }

  Future<UserEntity?> _collectRealProfile() async {
    DateTime? birthday;
    var gender = UserGenderEntity.male;
    final heightController = TextEditingController();
    final weightController = TextEditingController();
    final locale = Localizations.localeOf(context);
    String t(String zh, String hant, String es, String en) =>
        uiText(locale, zh: zh, hant: hant, es: es, en: en);
    final result = await showDialog<UserEntity>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          final height = double.tryParse(
            heightController.text.trim().replaceAll(',', '.'),
          );
          final weight = double.tryParse(
            weightController.text.trim().replaceAll(',', '.'),
          );
          final now = DateTime.now();
          final age = birthday == null
              ? null
              : now.year -
                    birthday!.year -
                    ((now.month < birthday!.month ||
                            (now.month == birthday!.month &&
                                now.day < birthday!.day))
                        ? 1
                        : 0);
          final valid =
              birthday != null &&
              age != null &&
              age >= 13 &&
              age <= 130 &&
              height != null &&
              height >= 30 &&
              height <= 300 &&
              weight != null &&
              weight >= 2 &&
              weight <= 640;
          return AlertDialog(
            title: Text(
              t(
                '演示档案需实填',
                '演示檔案需實填',
                'La demo necesita tus datos reales',
                'Demo needs your real basics',
              ),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t(
                      '生日、身高、体重为必填（诸多计算依据于此），演示档案不豁免。',
                      '生日、身高、體重為必填（諸多計算依據於此），演示檔案不豁免。',
                      'Fecha de nacimiento, altura y peso son obligatorios; el perfil demo no está exento.',
                      'Birthday, height and weight are required; the demo profile is not exempt.',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Semantics(
                    identifier: 'onboarding-demo-birthday',
                    child: OutlinedButton(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: dialogContext,
                          initialDate: DateTime(now.year - 30),
                          firstDate: DateTime(now.year - 130),
                          lastDate: now,
                        );
                        if (picked != null) {
                          setDialogState(() => birthday = picked);
                        }
                      },
                      child: Text(
                        birthday == null
                            ? t(
                                '选择生日（必填）',
                                '選擇生日（必填）',
                                'Elige fecha de nacimiento (obligatorio)',
                                'Pick birthday (required)',
                              )
                            : '${birthday!.year}-${birthday!.month.toString().padLeft(2, '0')}-${birthday!.day.toString().padLeft(2, '0')}',
                      ),
                    ),
                  ),
                  TextField(
                    controller: heightController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: t(
                        '身高 cm（必填）',
                        '身高 cm（必填）',
                        'Altura cm (obligatorio)',
                        'Height cm (required)',
                      ),
                    ),
                    onChanged: (_) => setDialogState(() {}),
                  ),
                  TextField(
                    controller: weightController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: t(
                        '体重 kg（必填）',
                        '體重 kg（必填）',
                        'Peso kg (obligatorio)',
                        'Weight kg (required)',
                      ),
                    ),
                    onChanged: (_) => setDialogState(() {}),
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<UserGenderEntity>(
                    segments: [
                      ButtonSegment(
                        value: UserGenderEntity.male,
                        label: Text(t('男', '男', 'Hombre', 'Male')),
                      ),
                      ButtonSegment(
                        value: UserGenderEntity.female,
                        label: Text(t('女', '女', 'Mujer', 'Female')),
                      ),
                      ButtonSegment(
                        value: UserGenderEntity.nonBinary,
                        label: Text(
                          t('非二元', '非二元', 'No binario', 'Non-binary'),
                        ),
                      ),
                    ],
                    selected: {gender},
                    onSelectionChanged: (sel) =>
                        setDialogState(() => gender = sel.first),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(t('取消', '取消', 'Cancelar', 'Cancel')),
              ),
              Semantics(
                identifier: 'onboarding-demo-confirm',
                child: FilledButton(
                  onPressed: valid
                      ? () => Navigator.of(dialogContext).pop(
                          UserEntity(
                            birthday: birthday!,
                            heightCM: height,
                            weightKG: weight,
                            gender: gender,
                            goal: UserWeightGoalEntity.loseWeight,
                            pal: UserPALEntity.active,
                            weeklyWeightGoalKg: -0.4,
                          ),
                        )
                      : null,
                  child: Text(
                    t('进入演示', '進入演示', 'Entrar en la demo', 'Start demo'),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
    heightController.dispose();
    weightController.dispose();
    return result;
  }

  Future<void> _launchUrl() async {
    // Read the locale before the await; the context must not be touched
    // afterwards without a mounted check.
    final policy = URLConst.privacyPolicyFor(
      Localizations.localeOf(context).languageCode,
    );

    // A device with no browser is the case worth reporting: this link is the
    // only way to read the policy the checkbox below asks you to accept, and
    // silently doing nothing reads as a broken tap.
    final opened = await tryLaunchExternalUrl(policy);

    if (opened || !mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(S.of(context).errorOpeningBrowser)));
  }
}

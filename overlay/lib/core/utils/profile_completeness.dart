import 'package:flutter/material.dart';
import 'package:opennutritracker/core/l10n/ui_text.dart';
import 'package:opennutritracker/core/domain/entity/user_entity.dart';
import 'package:opennutritracker/core/domain/entity/weight_log_entity.dart';
import 'package:opennutritracker/core/domain/usecase/add_weight_log_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/add_user_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_config_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_user_usecase.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/core/utils/profile_fields.dart';

export 'package:opennutritracker/core/utils/profile_fields.dart';

/// Guided completion for a legacy profile with invalid basics.
/// Never locks the user out: cancelling leaves the app usable
/// and the prompt returns next launch. Demo profiles are
/// exempt (fictional persona by design; exit demo instead).
Future<void> maybePromptProfileCompletion(BuildContext context) async {
  try {
    final config = await locator<GetConfigUsecase>().getConfig();
    if (config.isDemoData) return;
    final user = await locator<GetUserUsecase>().getUserData();
    final invalid = invalidProfileFields(user);
    if (invalid.isEmpty || !context.mounted) return;
    final locale = Localizations.localeOf(context);
    String t(String zh, String hant, String es, String en) =>
        uiText(locale, zh: zh, hant: hant, es: es, en: en);
    DateTime? birthday = invalid.contains('birthday') ? null : user.birthday;
    final heightController = TextEditingController(
      text: invalid.contains('height') ? '' : user.heightCM.toString(),
    );
    final weightController = TextEditingController(
      text: invalid.contains('weight') ? '' : user.weightKG.toString(),
    );
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          final height = double.tryParse(
            heightController.text.trim().replaceAll(',', '.'),
          );
          final weight = double.tryParse(
            weightController.text.trim().replaceAll(',', '.'),
          );
          final candidate = UserEntity(
            birthday: birthday ?? DateTime.now(),
            heightCM: height ?? 0,
            weightKG: weight ?? 0,
            gender: user.gender,
            goal: user.goal,
            pal: user.pal,
          );
          final valid =
              birthday != null && invalidProfileFields(candidate).isEmpty;
          return AlertDialog(
            title: Text(
              t(
                '请补全档案',
                '請補全檔案',
                'Completa tu perfil',
                'Complete your profile',
              ),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t(
                      '生日、身高、体重为必填（诸多计算依据于此），当前档案有缺失或异常值。',
                      '生日、身高、體重為必填（諸多計算依據於此），目前檔案有缺失或異常值。',
                      'Fecha de nacimiento, altura y peso son obligatorios; faltan datos o hay valores no válidos.',
                      'Birthday, height and weight are required; this profile has missing or invalid values.',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Semantics(
                    identifier: 'profile-completion-birthday',
                    child: OutlinedButton(
                      onPressed: () async {
                        final now = DateTime.now();
                        final picked = await showDatePicker(
                          context: dialogContext,
                          initialDate: birthday ?? DateTime(now.year - 30),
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
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(t('稍后再说', '稍後再說', 'Más tarde', 'Later')),
              ),
              Semantics(
                identifier: 'profile-completion-save',
                child: FilledButton(
                  onPressed: valid
                      ? () async {
                          user.birthday = birthday!;
                          user.heightCM = height!;
                          user.weightKG = weight!;
                          await locator<AddUserUsecase>().addUser(user);
                          // fix26.46 (row26): completion weight is a
                          // reading, not only profile state — log it
                          // (logical day) so per-kg history locks it
                          // instead of profile-fallback backfill.
                          final now = DateTime.now();
                          await locator<AddWeightLogUsecase>().addEntry(
                            WeightLogEntity(
                              date: DateTime(now.year, now.month, now.day),
                              weightKg: weight,
                            ),
                          );
                          if (dialogContext.mounted) {
                            Navigator.of(dialogContext).pop(true);
                          }
                        }
                      : null,
                  child: Text(t('保存', '儲存', 'Guardar', 'Save')),
                ),
              ),
            ],
          );
        },
      ),
    );
    heightController.dispose();
    weightController.dispose();
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            t('档案已补全', '檔案已補全', 'Perfil completado', 'Profile completed'),
          ),
        ),
      );
    }
  } catch (_) {
    // Advisory only: a completion-prompt failure must never
    // block entry to the app.
  }
}

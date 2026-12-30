import 'package:flutter/material.dart';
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
    final zh = Localizations.localeOf(context).languageCode == 'zh';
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
            title: Text(zh ? '请补全档案' : 'Complete your profile'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    zh
                        ? '生日、身高、体重为必填（诸多计算依据于此），当前档案有缺失或异常值。'
                        : 'Birthday, height and weight are required; this profile has missing or invalid values.',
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
                            ? (zh ? '选择生日（必填）' : 'Pick birthday (required)')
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
                      labelText: zh ? '身高 cm（必填）' : 'Height cm (required)',
                    ),
                    onChanged: (_) => setDialogState(() {}),
                  ),
                  TextField(
                    controller: weightController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: zh ? '体重 kg（必填）' : 'Weight kg (required)',
                    ),
                    onChanged: (_) => setDialogState(() {}),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(zh ? '稍后再说' : 'Later'),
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
                  child: Text(zh ? '保存' : 'Save'),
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
        SnackBar(content: Text(zh ? '档案已补全' : 'Profile completed')),
      );
    }
  } catch (_) {
    // Advisory only: a completion-prompt failure must never
    // block entry to the app.
  }
}

import 'package:flutter/material.dart';
import 'package:opennutritracker/core/l10n/ui_text.dart';
import 'package:opennutritracker/features/settings/domain/backup_profile_identity.dart';

String _t(
  BuildContext context, {
  required String zh,
  required String hant,
  required String es,
  required String en,
}) =>
    uiText(Localizations.localeOf(context), zh: zh, hant: hant, es: es, en: en);

String _displayName(BuildContext context, BackupProfileIdentity? profile) {
  final name = profile?.name.trim() ?? '';
  if (name.isNotEmpty) return name;
  return _t(
    context,
    zh: '未命名档案',
    hant: '未命名檔案',
    es: 'perfil sin nombre',
    en: 'unnamed profile',
  );
}

/// Four-language profile line for an import confirmation
/// (fix26.70, A15). Always returns a line: same-profile is stated
/// plainly, a different profile and a legacy backup with no
/// identity both warn. The warning never blocks — restoring on a
/// new device legitimately has a different profile id.
String backupProfileLine(
  BuildContext context, {
  required BackupProfileIdentity? backup,
  required BackupProfileIdentity? active,
}) {
  final match = assessBackupProfile(backup, active);
  final backupName = _displayName(context, backup);
  final activeName = _displayName(context, active);
  return switch (match) {
    BackupProfileMatch.same => _t(
      context,
      zh: '备份档案：「$backupName」（与当前档案一致）',
      hant: '備份檔案：「$backupName」（與目前檔案一致）',
      es: 'Perfil de la copia: «$backupName» (coincide con el actual)',
      en: 'Backup profile: "$backupName" (matches the current profile)',
    ),
    BackupProfileMatch.different => _t(
      context,
      zh: '⚠ 这份备份来自档案「$backupName」，当前档案是「$activeName」。继续导入会把数据合并进当前档案。换手机或新档案恢复时档案不同是正常的；如果这不是你想导入的档案，请取消，先切换到对应档案。',
      hant:
          '⚠ 這份備份來自檔案「$backupName」，目前檔案是「$activeName」。繼續匯入會把資料合併進目前檔案。換手機或新檔案恢復時檔案不同是正常的；如果這不是你想匯入的檔案，請取消，先切換到對應檔案。',
      es: '⚠ Esta copia viene del perfil «$backupName» y el perfil actual es «$activeName». Si continúas, los datos se fusionarán en el perfil actual. Es normal al restaurar en un móvil nuevo o un perfil nuevo; si no es el perfil que querías, cancela y cambia primero al perfil correcto.',
      en: '⚠ This backup comes from profile "$backupName"; the current profile is "$activeName". Continuing merges the data into the current profile. That is normal when restoring on a new phone or into a new profile; if this is not the profile you meant, cancel and switch to the right profile first.',
    ),
    BackupProfileMatch.unknown => _t(
      context,
      zh: '⚠ 这份备份没有档案标识（旧版导出），无法核对它属于哪个档案。继续导入会把数据合并进当前档案「$activeName」。',
      hant: '⚠ 這份備份沒有檔案標識（舊版匯出），無法核對它屬於哪個檔案。繼續匯入會把資料合併進目前檔案「$activeName」。',
      es: '⚠ Esta copia no lleva identificación de perfil (exportación antigua), así que no se puede comprobar a qué perfil pertenece. Si continúas, los datos se fusionarán en el perfil actual «$activeName».',
      en: '⚠ This backup has no profile identity (exported by an older version), so its source profile cannot be verified. Continuing merges the data into the current profile "$activeName".',
    ),
  };
}

/// Standalone warning dialog for import paths that otherwise have
/// no confirmation step (zip JSON/CSV). Returns true to proceed.
/// Callers only show it when the match is not
/// [BackupProfileMatch.same].
Future<bool> showBackupProfileWarningDialog(
  BuildContext context, {
  required BackupProfileIdentity? backup,
  required BackupProfileIdentity? active,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(
        _t(
          context,
          zh: '档案不符警告',
          hant: '檔案不符警告',
          es: 'Aviso de perfil distinto',
          en: 'Profile mismatch warning',
        ),
      ),
      content: Text(backupProfileLine(context, backup: backup, active: active)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(
            _t(
              context,
              zh: '取消导入',
              hant: '取消匯入',
              es: 'Cancelar',
              en: 'Cancel import',
            ),
          ),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(
            _t(
              context,
              zh: '仍要导入',
              hant: '仍要匯入',
              es: 'Importar igualmente',
              en: 'Import anyway',
            ),
          ),
        ),
      ],
    ),
  );
  return confirmed == true;
}

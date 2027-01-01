import 'package:flutter/material.dart';
import 'package:opennutritracker/core/l10n/ui_text.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/features/diary/presentation/bloc/calendar_day_bloc.dart';
import 'package:opennutritracker/features/diary/presentation/bloc/diary_bloc.dart';
import 'package:opennutritracker/features/home/presentation/bloc/home_bloc.dart';
import 'package:opennutritracker/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:opennutritracker/features/settings/domain/usecase/export_data_usecase.dart';
import 'package:opennutritracker/features/settings/presentation/bloc/export_import_bloc.dart';
import 'package:opennutritracker/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:opennutritracker/features/settings/presentation/widgets/backup_profile_warning.dart';
import 'package:opennutritracker/features/settings/presentation/widgets/export_import_error_text.dart';
import 'package:opennutritracker/features/trends/presentation/bloc/trends_bloc.dart';
import 'package:opennutritracker/generated/l10n.dart';

/// Export / Import App Data dialog. A SegmentedButton at the top picks
/// which format the user is working with — JSON (the canonical
/// backup-and-restore format the app round-trips through) or CSV (a
/// spreadsheet-friendly view).
///
/// Both segments support Export and Import. The asymmetry is that CSV
/// export omits recipes (the nested-ingredient shape doesn't flatten
/// cleanly) and CSV import therefore doesn't restore recipes either —
/// a user who wants their recipes in a backup should pick JSON.
class ExportImportDialog extends StatefulWidget {
  const ExportImportDialog({super.key});

  @override
  State<ExportImportDialog> createState() => _ExportImportDialogState();
}

class _ExportImportDialogState extends State<ExportImportDialog> {
  final _exportImportBloc = locator<ExportImportBloc>();
  final _homeBloc = locator<HomeBloc>();
  final _diaryBloc = locator<DiaryBloc>();
  final _calendarDayBloc = locator<CalendarDayBloc>();

  ExportFormat _exportFormat = ExportFormat.json;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        S.of(context).exportImportAppDataLabel,
        overflow: TextOverflow.ellipsis,
        maxLines: 2,
      ),
      content: Wrap(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<ExportFormat>(
                segments: const [
                  ButtonSegment(value: ExportFormat.json, label: Text('JSON')),
                  ButtonSegment(value: ExportFormat.csv, label: Text('CSV')),
                ],
                selected: {_exportFormat},
                onSelectionChanged: (next) {
                  setState(() => _exportFormat = next.first);
                  // Clear any success/error chrome left over from a
                  // previous export so the description re-appears under
                  // the new format selection.
                  _exportImportBloc.add(ResetExportImportStateEvent());
                },
              ),
              if (_exportFormat == ExportFormat.csv) ...[
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 18,
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        // R051 positioning: CSV is a spreadsheet
                        // report (rows round-trip), JSON is the
                        // full backup.
                        '${S.of(context).exportImportCsvRecipesNote}\n'
                        '${uiText(Localizations.localeOf(context), zh: 'CSV 为表格报告（记录行可回导入，含估算标记/盐钠选用/污染物等字段）；完整备份（含食谱/设置）请用 JSON。', hant: 'CSV 為表格報告（記錄列可回匯入，含估算標記/鹽鈉選用/污染物等欄位）；完整備份（含食譜/設定）請用 JSON。', es: 'CSV es un informe en tabla (las filas se pueden reimportar, con marcas de estimación, elección sal/sodio y contaminantes); para copia completa (recetas/ajustes) usa JSON.', en: 'CSV is a spreadsheet report (record rows re-import, incl. estimate marks, salt/sodium choice and pollutant fields); use JSON for a full backup (recipes/settings).')}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              BlocBuilder<ExportImportBloc, ExportImportState>(
                bloc: _exportImportBloc,
                builder: (context, state) {
                  if (state is ExportImportInitial) {
                    return Text(
                      S.of(context).exportImportDescription,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 15,
                    );
                  } else if (state is ExportImportLoadingState) {
                    return const LinearProgressIndicator();
                  } else if (state is ExportImportSuccess) {
                    refreshScreens();
                    return Row(
                      children: [
                        Icon(
                          Icons.check_circle,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(S.of(context).exportImportSuccessLabel),
                        ),
                      ],
                    );
                  } else if (state is ExportImportError) {
                    return Row(
                      children: [
                        Icon(
                          Icons.error,
                          color: Theme.of(context).colorScheme.error,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            exportImportErrorText(S.of(context), state.reason),
                          ),
                        ),
                      ],
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ],
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () =>
              _exportImportBloc.add(ExportDataEvent(format: _exportFormat)),
          child: Text(S.of(context).exportAction),
        ),
        TextButton(
          onPressed: () => _exportImportBloc.add(
            ImportDataEvent(
              format: _exportFormat,
              // fix26.70 (A15): warn before writing when the
              // bundle came from another profile (or carries no
              // identity); the user can still proceed.
              confirmProfile: (backup, active) =>
                  showBackupProfileWarningDialog(
                    context,
                    backup: backup,
                    active: active,
                  ),
            ),
          ),
          child: Text(S.of(context).importAction),
        ),
      ],
    );
  }

  void refreshScreens() {
    _homeBloc.add(const LoadItemsEvent());
    _diaryBloc.add(const LoadDiaryYearEvent());
    _calendarDayBloc.add(RefreshCalendarDayEvent());
    // A restore can replace the goal settings (#1363): the Settings
    // dialogs, the Profile water goal and Trends' goal lines read them
    // from blocs that keep their loaded state until told to reload.
    locator<SettingsBloc>().add(LoadSettingsEvent());
    locator<ProfileBloc>().add(LoadProfileEvent());
    final trendsBloc = locator<TrendsBloc>();
    final trendsState = trendsBloc.state;
    if (trendsState is TrendsLoaded) {
      trendsBloc.add(LoadTrendsEvent(rangeDays: trendsState.rangeDays));
    }
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logging/logging.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/presentation/scanner_orientation_mixin.dart';
import 'package:opennutritracker/core/presentation/widgets/error_dialog.dart';
import 'package:opennutritracker/core/styles/app_palette.dart';
import 'package:opennutritracker/core/styles/dimens.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/core/utils/navigation_options.dart';
import 'package:opennutritracker/core/utils/shared_payload_router.dart';
import 'package:opennutritracker/features/add_meal/presentation/log_tray.dart';
import 'package:opennutritracker/features/add_meal/presentation/add_meal_type.dart';
import 'package:opennutritracker/features/add_meal/presentation/screens/paste_nutrition_label_screen.dart';
import 'package:opennutritracker/features/home/presentation/screens/import_activity_scanner_screen.dart';
import 'package:opennutritracker/features/home/presentation/screens/import_meal_scanner_screen.dart';
import 'package:opennutritracker/features/meal_detail/meal_detail_screen.dart';
import 'package:opennutritracker/features/recipes/presentation/screens/import_recipe_scanner_screen.dart';
import 'package:opennutritracker/features/scanner/presentation/scanner_bloc.dart';
import 'package:opennutritracker/features/scanner/util/barcode_check_digit.dart';
import 'package:opennutritracker/features/scanner/util/scan_capture.dart';
import 'package:opennutritracker/generated/l10n.dart';
import 'package:opennutritracker/core/l10n/ui_text.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen>
    with WidgetsBindingObserver, ScannerOrientationMixin {
  final log = Logger('ScannerScreen');

  String _t(
    BuildContext context, {
    required String zh,
    required String hant,
    required String es,
    required String en,
  }) => uiText(
    Localizations.localeOf(context),
    zh: zh,
    hant: hant,
    es: es,
    en: en,
  );

  String? _scannedBarcode;
  IntakeTypeEntity? _intakeTypeEntity;
  LogTray? _logTray;
  DateTime? _day;
  bool _pickMode = false;
  // BlocBuilder can rebuild for [ScannerLoadedState] more than once before
  // the scanner route is fully unmounted (e.g. the route-transition's
  // parent rebuild propagates down). Without this latch, the second
  // microtask races against the now-removed scanner and ends up popping
  // whichever route is on top — in the recipe ingredient flow that's the
  // quantity-dialog bottom sheet, which then crashes with a result-type
  // mismatch. The latch makes the post-load navigation idempotent.
  bool _navigatedAfterLoad = false;

  /// Shown when the camera has not recognised anything for a while —
  /// on iOS Safari barcode scanning is limited and often never fires,
  /// so point at manual entry instead of leaving a silent camera.
  bool _showNoDetectHint = false;
  Timer? _noDetectTimer;

  /// Set the moment a capture detects something with no usable
  /// product code (empty value / non-product code), or the screen
  /// was opened with an empty initial barcode — the prompt names
  /// manual entry at once instead of a silent camera (audit
  /// residual item 7). Cleared once a usable code is read.
  bool _showEmptyScanHint = false;

  late ScannerBloc _scannerBloc;
  // MobileScanner stops but doesn't dispose externally-owned controllers.
  late final MobileScannerController _cameraController;

  @override
  void initState() {
    super.initState();
    _scannerBloc = locator<ScannerBloc>();
    _cameraController = MobileScannerController();
    WidgetsBinding.instance.addObserver(this);
    _noDetectTimer = Timer(const Duration(seconds: 8), () {
      if (mounted && _scannedBarcode == null) {
        setState(() => _showNoDetectHint = true);
      }
    });
  }

  @override
  void dispose() {
    _noDetectTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_cameraController.dispose());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_cameraController.value.hasCameraPermission) return;
    switch (state) {
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        unawaited(_cameraController.stop());
      case AppLifecycleState.resumed:
        unawaited(_cameraController.start());
      case AppLifecycleState.inactive:
        break;
    }
  }

  @override
  void didChangeDependencies() {
    final args =
        ModalRoute.of(context)?.settings.arguments as ScannerScreenArguments;
    _intakeTypeEntity = args.intakeTypeEntity;
    _day = args.day;
    _logTray = args.logTray;
    _pickMode = args.pickMode;
    final initialBarcode = args.initialBarcode?.trim();
    if (initialBarcode != null && _scannedBarcode == null) {
      if (initialBarcode.isEmpty) {
        // An empty code is not a lookup: say so and leave the
        // camera + manual-entry button on screen.
        _showEmptyScanHint = true;
      } else {
        _scannedBarcode = initialBarcode;
        _scannerBloc.add(ScannerLoadProductEvent(barcode: initialBarcode));
      }
    }
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = isDark ? AppPalette.dark : AppPalette.light;
    return BlocBuilder<ScannerBloc, ScannerState>(
      bloc: _scannerBloc,
      builder: (context, state) {
        if (state is ScannerInitial) {
          if (_scannedBarcode != null) {
            return Scaffold(
              backgroundColor: palette.canvas,
              appBar: AppBar(backgroundColor: palette.canvas),
              body: const Center(child: CircularProgressIndicator()),
            );
          }
          return _getScannerContent(context);
        } else if (state is ScannerLoadingState) {
          return Scaffold(
            backgroundColor: palette.canvas,
            appBar: AppBar(backgroundColor: palette.canvas),
            body: const Center(child: CircularProgressIndicator()),
          );
        } else if (state is ScannerLoadedState) {
          // Push new route after build
          if (!_navigatedAfterLoad) {
            _navigatedAfterLoad = true;
            Future.microtask(() {
              if (!context.mounted) return;
              if (_pickMode) {
                // Recipe ingredient picker — hand the loaded MealEntity back
                // to whoever pushed us instead of routing into the meal-detail
                // logging flow.
                Navigator.of(context).pop(state.product);
                return;
              }
              Navigator.of(context).pushReplacementNamed(
                NavigationOptions.mealDetailRoute,
                arguments: MealDetailScreenArguments(
                  state.product,
                  _intakeTypeEntity!,
                  _day!,
                  state.usesImperialUnits,
                  logTray: _logTray,
                ),
              );
            });
          }
        } else if (state is ScannerFailedState) {
          return Scaffold(
            backgroundColor: palette.canvas,
            appBar: AppBar(backgroundColor: palette.canvas),
            body: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(Dimens.spacing16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ErrorDialog(
                      errorText:
                          state.type == ScannerFailedStateType.productNotFound
                          ? S.of(context).errorProductNotFound
                          : S.of(context).errorFetchingProductData,
                      onRefreshPressed: _onRefreshButtonPressed,
                    ),
                    const SizedBox(height: Dimens.spacing16),
                    Text(
                      _t(
                        context,
                        zh: '扫码失败或查不到这个产品时，可以改手动输入条码，或拍照粘贴营养标签手动建这个食物。',
                        hant: '掃碼失敗或查不到這個產品時，可以改手動輸入條碼，或拍照粘貼營養標籤手動建這個食物。',
                        es: 'Si el escaneo falla o el producto no aparece, escribe el código a mano o pega la etiqueta nutricional.',
                        en: 'If scanning fails or the product is not found, type the barcode or paste the nutrition label instead.',
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: Dimens.spacing12),
                    Semantics(
                      identifier: 'scanner-failed-manual-entry',
                      child: FilledButton.icon(
                        onPressed: () {
                          _scannedBarcode = null;
                          _showManualEntryDialog(context);
                        },
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            vertical: Dimens.spacing16,
                          ),
                        ),
                        icon: const Icon(Icons.keyboard_rounded),
                        label: Text(
                          _t(
                            context,
                            zh: '手动输入条码',
                            hant: '手動輸入條碼',
                            es: 'Escribir código',
                            en: 'Type barcode',
                          ),
                        ),
                      ),
                    ),
                    if (!_pickMode) ...[
                      const SizedBox(height: Dimens.spacing12),
                      Semantics(
                        identifier: 'scanner-failed-paste-label',
                        child: OutlinedButton.icon(
                          onPressed: _openPasteLabel,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              vertical: Dimens.spacing16,
                            ),
                          ),
                          icon: const Icon(Icons.content_paste_rounded),
                          label: Text(
                            _t(
                              context,
                              zh: '拍照粘贴营养标签',
                              hant: '拍照粘貼營養標籤',
                              es: 'Pegar etiqueta nutricional',
                              en: 'Paste nutrition label',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        }
        // Loaded (navigating away in a microtask) or any other
        // transient state: a spinner, never a blank screen.
        return Scaffold(
          backgroundColor: palette.canvas,
          appBar: AppBar(backgroundColor: palette.canvas),
          body: const Center(child: CircularProgressIndicator()),
        );
      },
    );
  }

  Scaffold _getScannerContent(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = isDark ? AppPalette.dark : AppPalette.light;
    return Scaffold(
      backgroundColor: palette.canvas,
      appBar: AppBar(
        backgroundColor: palette.canvas,
        toolbarHeight: MediaQuery.textScalerOf(context).scale(kToolbarHeight),
        title: Text(
          S.of(context).scanProductLabel,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            icon: ValueListenableBuilder(
              valueListenable: _cameraController,
              builder: (context, state, child) {
                switch (state.torchState) {
                  case TorchState.off || TorchState.unavailable:
                    return Icon(
                      Icons.flash_off_rounded,
                      color: palette.textMuted,
                    );
                  case TorchState.on || TorchState.auto:
                    return const Icon(Icons.flash_on_rounded);
                }
              },
            ),
            onPressed: () => _cameraController.toggleTorch(),
          ),
          IconButton(
            icon: const Icon(Icons.flip_camera_android_rounded),
            onPressed: () => _cameraController.switchCamera(),
          ),
          buildPortraitLockAction(context),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: MobileScanner(
              controller: _cameraController,
              // Never a silent blank/black rectangle (Orion
              // BUILD-17): while the camera starts, and when it
              // cannot start at all, say so and point at the
              // manual-entry button below.
              placeholderBuilder: (context) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(Dimens.spacing24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: Dimens.spacing16),
                      Text(
                        _t(
                          context,
                          zh: '正在打开相机…若长时间空白，可能是相机权限未开或此浏览器不支持扫码，请改用下方「手动输入条码」。',
                          hant:
                              '正在打開相機…若長時間空白，可能是相機權限未開或此瀏覽器不支援掃碼，請改用下方「手動輸入條碼」。',
                          es: 'Abriendo la cámara… Si sigue en blanco, revisa el permiso o escribe el código abajo.',
                          en: 'Opening camera… If it stays blank, camera permission may be off or this browser cannot scan — type the barcode below.',
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
              errorBuilder: (context, error) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(Dimens.spacing24),
                  child: Text(
                    _t(
                      context,
                      zh: '相机扫码不可用（权限未开或 iOS Safari 扫码受限）。请改用下方「手动输入条码」。',
                      hant: '相機掃碼不可用（權限未開或 iOS Safari 掃碼受限）。請改用下方「手動輸入條碼」。',
                      es: 'La cámara no está disponible (permiso o Safari). Escribe el código abajo.',
                      en: 'Camera scanning is unavailable (permission off or iOS Safari limits). Type the barcode below.',
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              onDetect: (capture) {
                if (_scannedBarcode != null) return;
                final List<Barcode> barcodes = capture.barcodes;

                // Shared-QR codes generated by the app's share dialog
                // arrive as plain text/url (not BarcodeType.product). If
                // one of these is recognised, hand off to the matching
                // import screen with the already-scanned code so the
                // user doesn't have to scan a second time. In pick mode
                // (recipe ingredient picker) we ignore these — handing
                // off would silently abandon the recipe builder mid-edit,
                // and a shared meal/recipe/activity isn't a single
                // ingredient anyway.
                if (!_pickMode) {
                  for (final barcode in barcodes) {
                    final raw = barcode.rawValue?.trim();
                    if (raw == null || raw.isEmpty) continue;
                    final kind = classifySharedPayload(raw);
                    if (kind != null) {
                      _scannedBarcode = raw;
                      log.fine('Shared payload found: $kind');
                      _routeToSharedImport(kind, raw);
                      return;
                    }
                  }
                }

                final verdict = classifyScanCapture(
                  barcodes.map(
                    (b) => (
                      rawValue: b.rawValue,
                      isProduct: b.type == BarcodeType.product,
                    ),
                  ),
                );
                switch (verdict.kind) {
                  case ScanCaptureKind.usableCode:
                    _showEmptyScanHint = false;
                    _scannedBarcode = verdict.code;
                    log.fine('Barcode found: ${verdict.code}');
                    _scannerBloc.add(
                      ScannerLoadProductEvent(barcode: verdict.code!),
                    );
                  case ScanCaptureKind.emptyOrUnusable:
                    // Detected something, read nothing usable:
                    // prompt now (manual entry is the button
                    // below), not after the no-detect timer.
                    if (!_showEmptyScanHint && mounted) {
                      setState(() => _showEmptyScanHint = true);
                    }
                  case ScanCaptureKind.noBarcode:
                    break;
                }
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(Dimens.spacing16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  identifier: 'scanner-empty-hint',
                  child: Text(
                    _showEmptyScanHint
                        ? uiEmptyBarcodeText(Localizations.localeOf(context))
                        : _showNoDetectHint
                        ? _t(
                            context,
                            zh: '扫码无反应？iOS Safari 扫码受限，请改手动输入条码。',
                            hant: '掃碼無反應？iOS Safari 掃碼受限，請改手動輸入條碼。',
                            es: '¿Sin respuesta? Safari limita el escaneo; escribe el código.',
                            en: 'No response? iOS Safari limits scanning — type the barcode.',
                          )
                        : _t(
                            context,
                            zh: '对准条码扫描；扫不出时可手动输入条码。',
                            hant: '對準條碼掃描；掃不出時可手動輸入條碼。',
                            es: 'Apunta al código; si no lee, escríbelo a mano.',
                            en: 'Point at the barcode; type it if it will not scan.',
                          ),
                    textAlign: TextAlign.center,
                    style: (_showEmptyScanHint || _showNoDetectHint)
                        ? TextStyle(
                            color: Theme.of(context).colorScheme.error,
                            fontWeight: FontWeight.w700,
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: Dimens.spacing12),
                Semantics(
                  identifier: 'scanner-manual-entry-open',
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      shape: Dimens.shapeM,
                      padding: const EdgeInsets.symmetric(
                        vertical: Dimens.spacing16,
                      ),
                    ),
                    icon: const Icon(Icons.keyboard_rounded),
                    label: Text(
                      _t(
                        context,
                        zh: '手动输入条码',
                        hant: '手動輸入條碼',
                        es: 'Escribir código',
                        en: 'Type barcode',
                      ),
                    ),
                    onPressed: () => _showManualEntryDialog(context),
                  ),
                ),
                if (!_pickMode) ...[
                  const SizedBox(height: Dimens.spacing12),
                  Semantics(
                    identifier: 'scanner-paste-label-open',
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        shape: Dimens.shapeM,
                        side: BorderSide(
                          color: palette.border,
                          width: Dimens.hairline,
                        ),
                        padding: const EdgeInsets.symmetric(
                          vertical: Dimens.spacing16,
                        ),
                      ),
                      icon: const Icon(Icons.content_paste_rounded),
                      label: Text(
                        _t(
                          context,
                          zh: '拍照粘贴营养标签（AI JSON）',
                          hant: '拍照粘貼營養標籤（AI JSON）',
                          es: 'Pegar etiqueta (AI JSON)',
                          en: 'Paste nutrition label (AI JSON)',
                        ),
                      ),
                      onPressed: _openPasteLabel,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openPasteLabel() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PasteNutritionLabelScreen(
          day: _day,
          intakeTypeEntity: _intakeTypeEntity,
          logTray: _logTray,
        ),
      ),
    );
  }

  Future<void> _showManualEntryDialog(BuildContext context) async {
    final controller = TextEditingController();
    final rootMessenger = ScaffoldMessenger.of(context);
    final invalidMessage = S.of(context).scannerManualEntryInvalid;

    final submitted = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        // Empty submit stays in the dialog with an explicit
        // error — closing silently read as "nothing happened"
        // (audit residual item 7).
        String? emptyError;
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) => AlertDialog(
            shape: Dimens.shapeL,
            title: Text(S.of(dialogContext).scannerManualEntryDialogTitle),
            content: Semantics(
              identifier: 'scanner-manual-entry-field',
              child: TextField(
                controller: controller,
                autofocus: true,
                keyboardType: TextInputType.text,
                textCapitalization: TextCapitalization.characters,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
                  LengthLimitingTextInputFormatter(20),
                ],
                onChanged: (_) {
                  if (emptyError != null) {
                    setDialogState(() => emptyError = null);
                  }
                },
                decoration: InputDecoration(
                  hintText: S.of(dialogContext).scannerManualEntryFieldHint,
                  errorText: emptyError,
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(S.of(dialogContext).scannerManualEntryCancel),
              ),
              Semantics(
                identifier: 'scanner-manual-entry-submit',
                child: TextButton(
                  onPressed: () {
                    final value = controller.text.trim();
                    if (value.isEmpty) {
                      setDialogState(
                        () => emptyError = uiEmptyBarcodeFieldText(
                          Localizations.localeOf(dialogContext),
                        ),
                      );
                      return;
                    }
                    Navigator.of(dialogContext).pop(value);
                  },
                  child: Text(S.of(dialogContext).scannerManualEntrySubmit),
                ),
              ),
            ],
          ),
        );
      },
    );

    if (!mounted) return;
    if (submitted == null || submitted.isEmpty) return;

    // Alphanumeric warehouse codes (FNSKU) have no check digit.
    if (RegExp(r'^\d+$').hasMatch(submitted) &&
        !isValidBarcodeCheckDigit(submitted)) {
      rootMessenger.showSnackBar(SnackBar(content: Text(invalidMessage)));
      return;
    }

    _scannedBarcode = submitted;
    log.fine('Manual barcode entered: $submitted');
    _scannerBloc.add(ScannerLoadProductEvent(barcode: submitted));
  }

  void _routeToSharedImport(SharedPayloadKind kind, String code) {
    // Pick-mode skips shared-payload handling entirely (see onDetect), so
    // by the time we land here `_intakeTypeEntity` and `_day` were set from
    // the logging-flow args.
    final intakeType = _intakeTypeEntity!;
    final day = _day!;
    final navigator = Navigator.of(context);
    Future.microtask(() {
      if (!mounted) return;
      switch (kind) {
        case SharedPayloadKind.meal:
          navigator.pushReplacementNamed(
            NavigationOptions.importMealScannerRoute,
            arguments: ImportMealScannerArguments(
              intakeType,
              AddMealExtension.fromIntakeTypeEntity(intakeType),
              day,
              initialCode: code,
            ),
          );
        case SharedPayloadKind.activity:
          navigator.pushReplacementNamed(
            NavigationOptions.importActivityScannerRoute,
            arguments: ImportActivityScannerArguments(initialCode: code),
          );
        case SharedPayloadKind.recipe:
          navigator.pushReplacementNamed(
            NavigationOptions.importRecipeScannerRoute,
            arguments: ImportRecipeScannerArguments(initialCode: code),
          );
      }
    });
  }

  void _onRefreshButtonPressed() {
    final barcode = _scannedBarcode;
    if (barcode != null) {
      _scannerBloc.add(ScannerLoadProductEvent(barcode: barcode));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(S.of(context).errorFetchingProductData)),
      );
    }
  }
}

class ScannerScreenArguments {
  // `day` and `intakeTypeEntity` are required for the normal logging flow
  // (the scanner routes into MealDetailScreen, which needs both). In
  // [ScannerScreenArguments.pick] they're left null because the screen
  // simply pops the scanned [MealEntity] back to its caller — the recipe
  // ingredient picker doesn't yet know which day or intake the user will
  // attach it to.
  final DateTime? day;
  final IntakeTypeEntity? intakeTypeEntity;
  final String? initialBarcode;
  final bool pickMode;

  /// The add-food screen's "To log" list, passed on to the detail screen a
  /// scan opens so that it adds there instead of logging.
  final LogTray? logTray;

  ScannerScreenArguments(
    DateTime forDay,
    IntakeTypeEntity forIntakeType, {
    this.initialBarcode,
    this.logTray,
  }) : day = forDay,
       intakeTypeEntity = forIntakeType,
       pickMode = false;

  /// Opens the scanner in "pick" mode: on a successful product load it pops
  /// the resulting [MealEntity] back to the caller instead of routing into
  /// the meal-detail logging screen. Used by the recipe ingredient picker.
  ScannerScreenArguments.pick({this.initialBarcode})
    : day = null,
      logTray = null,
      intakeTypeEntity = null,
      pickMode = true;
}

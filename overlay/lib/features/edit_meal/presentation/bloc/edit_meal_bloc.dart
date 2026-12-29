import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:opennutritracker/core/data/data_source/custom_meal_data_source.dart';
import 'package:opennutritracker/core/data/dbo/intake_dbo.dart';
import 'package:opennutritracker/core/data/dbo/meal_dbo.dart';
import 'package:opennutritracker/core/data/repository/config_repository.dart';
import 'package:opennutritracker/core/data/repository/favourite_meal_repository.dart';
import 'package:opennutritracker/core/data/repository/intake_repository.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/usecase/add_tracked_day_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_config_usecase.dart';
import 'package:opennutritracker/core/utils/barcode_validator.dart';
import 'package:opennutritracker/core/utils/extensions.dart';
import 'package:opennutritracker/core/utils/calc/fix24_rules.dart';
import 'package:opennutritracker/core/utils/id_generator.dart';
import 'package:opennutritracker/core/utils/tracked_day_lock.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_field_catalog.dart';
import 'package:opennutritracker/features/add_meal/util/per_dose.dart';

part 'edit_meal_state.dart';

part 'edit_meal_event.dart';

/// Computes the per-100g scale factor for a typed base-quantity string.
///
/// `createNewMealEntity` multiplies every typed nutriment by this factor
/// before storing it on the per-100g fields, so values typed at the
/// user's chosen base quantity land in the canonical "per 100" slot.
/// Lifted out of the bloc so it can be unit-tested directly without
/// instantiating the bloc's dependency graph — see
/// `test/unit_test/edit_meal_simple_mode_scale_test.dart` for the
/// regression coverage on Simple-mode (#232).
///
/// A base of 0 falls back to the no-op factor like unparseable input does:
/// `100 / 0` is infinite, and a nutriment typed as 0 times infinity is NaN,
/// which reached the stored meal, the intake and the day's totals, and
/// blanked every card that rounds a total with `toInt()` (#1254).
double factorTo100gFromBase(String baseQuantity) {
  final parsed = parseLenientDouble(baseQuantity);
  return (parsed != null && parsed.isFinite && parsed > 0) ? (100 / parsed) : 1;
}

/// The code an edited meal is saved with, given the Barcode field.
///
/// `null` keeps the old code. A typed or scanned barcode replaces it. An
/// empty string is a blanked field: it clears the barcode a custom meal had,
/// and the meal gets a fresh internal id in its place, the kind
/// `MealEntity.empty()` gives a new custom meal, so it stays identified by a
/// code rather than falling back to its name. A code the field never showed
/// (an internal id) and an Open Food Facts or FDC product's code are kept.
/// [newId] makes the fresh id.
String? codeAfterEdit(
  MealEntity oldMealEntity,
  String? barcodeOverride, {
  String Function() newId = IdGenerator.getUniqueID,
}) {
  final oldCode = oldMealEntity.code;
  if (barcodeOverride != null && barcodeOverride.isNotEmpty) {
    return barcodeOverride;
  }
  // Editing a local-library entry mints a fresh own identity
  // (GY 2026-12-22 23:21): keeping 'library:…' made search dedupe
  // swallow the supplemented copy behind the library original.
  if (oldCode != null && oldCode.startsWith('library:')) return newId();
  if (barcodeOverride == null) return oldCode;
  final hadBarcode =
      oldMealEntity.source == MealSourceEntity.custom &&
      oldCode != null &&
      isBarcodeFormatValid(oldCode);
  return hadBarcode ? newId() : oldCode;
}

/// [n] with a replaced extra map / estimate marks, every other
/// field carried over. (The entity's own copyWith only carries the
/// macros and would wipe the micronutrient slots.)
MealNutrimentsEntity _withExtraAndMarks(
  MealNutrimentsEntity n,
  Map<String, double>? extra,
  List<String>? marks,
) => MealNutrimentsEntity(
  energyKcal100: n.energyKcal100,
  carbohydrates100: n.carbohydrates100,
  fat100: n.fat100,
  proteins100: n.proteins100,
  sugars100: n.sugars100,
  saturatedFat100: n.saturatedFat100,
  fiber100: n.fiber100,
  monounsaturatedFat100: n.monounsaturatedFat100,
  polyunsaturatedFat100: n.polyunsaturatedFat100,
  transFat100: n.transFat100,
  cholesterol100: n.cholesterol100,
  sodium100: n.sodium100,
  salt100: n.salt100,
  potassium100: n.potassium100,
  magnesium100: n.magnesium100,
  calcium100: n.calcium100,
  iron100: n.iron100,
  zinc100: n.zinc100,
  phosphorus100: n.phosphorus100,
  vitaminA100: n.vitaminA100,
  vitaminC100: n.vitaminC100,
  vitaminD100: n.vitaminD100,
  vitaminB6100: n.vitaminB6100,
  vitaminB12100: n.vitaminB12100,
  niacin100: n.niacin100,
  dryResidue100: n.dryResidue100,
  bicarbonate100: n.bicarbonate100,
  chloride100: n.chloride100,
  extraNutrients100: extra,
  estimatedNutrientIds: marks,
  saltSodiumBasis: n.saltSodiumBasis,
);

/// The same meal under a different [code]; nothing else moves.
MealEntity mealWithCode(MealEntity meal, String? code) => MealEntity(
  code: code,
  name: meal.name,
  brands: meal.brands,
  thumbnailImageUrl: meal.thumbnailImageUrl,
  mainImageUrl: meal.mainImageUrl,
  url: meal.url,
  mealQuantity: meal.mealQuantity,
  mealUnit: meal.mealUnit,
  servingQuantity: meal.servingQuantity,
  servingUnit: meal.servingUnit,
  servingSize: meal.servingSize,
  nutriments: meal.nutriments,
  source: meal.source,
  backendSource: meal.backendSource,
  machineTranslatedName: meal.machineTranslatedName,
  servingSizeIsLocalized: meal.servingSizeIsLocalized,
  portions: meal.portions,
  portionsUnavailable: meal.portionsUnavailable,
  localImagePath: meal.localImagePath,
  detailed: meal.detailed,
);

/// The same meal with different [nutriments]; nothing else moves.
/// Used when the salt/sodium choice (P1-01) is made in the save
/// dialog after the meal was built from the form.
MealEntity mealWithNutriments(
  MealEntity meal,
  MealNutrimentsEntity nutriments,
) => MealEntity(
  code: meal.code,
  name: meal.name,
  brands: meal.brands,
  thumbnailImageUrl: meal.thumbnailImageUrl,
  mainImageUrl: meal.mainImageUrl,
  url: meal.url,
  mealQuantity: meal.mealQuantity,
  mealUnit: meal.mealUnit,
  servingQuantity: meal.servingQuantity,
  servingUnit: meal.servingUnit,
  servingSize: meal.servingSize,
  nutriments: nutriments,
  source: meal.source,
  backendSource: meal.backendSource,
  machineTranslatedName: meal.machineTranslatedName,
  servingSizeIsLocalized: meal.servingSizeIsLocalized,
  portions: meal.portions,
  portionsUnavailable: meal.portionsUnavailable,
  localImagePath: meal.localImagePath,
  detailed: meal.detailed,
);

/// Custom meal form view mode (#232). Persisted on ConfigDBO so the form
/// remembers which view the user prefers between sessions.
enum CustomMealFormMode {
  simple,
  advanced;

  static CustomMealFormMode fromString(String? value) {
    if (value == advanced.name) return advanced;
    // Simple is the default for new users and for any unrecognised value:
    // it removes the per-100g cognitive load and matches the most common
    // request from the people who filed #232.
    return simple;
  }
}

class EditMealBloc extends Bloc<EditMealEvent, EditMealState> {
  final GetConfigUsecase _getConfigUsecase;
  final CustomMealDataSource _customMealDataSource; // #267
  final ConfigRepository _configRepository;
  final FavouriteMealRepository _favouriteMealRepository; // #1307
  final IntakeRepository _intakeRepository; // #1417
  final AddTrackedDayUsecase? _addTrackedDayUsecase;

  /// The id a cleared barcode is replaced with, made once per editor. A Save
  /// retried after a failed one then saves the same meal again rather than a
  /// second one beside it, and moves the diary entries to the same id the
  /// first attempt may already have moved some of them to (#1417).
  String? _clearedBarcodeId;

  EditMealBloc(
    this._getConfigUsecase,
    this._customMealDataSource,
    this._configRepository,
    this._favouriteMealRepository,
    this._intakeRepository, {
    AddTrackedDayUsecase? addTrackedDayUsecase,
  }) : _addTrackedDayUsecase = addTrackedDayUsecase,
       super(EditMealInitial()) {
    on<InitializeEditMealEvent>((event, emit) async {
      emit(EditMealLoadingState());

      final config = await _getConfigUsecase.getConfig();
      final mode = CustomMealFormMode.fromString(
        await _configRepository.getCustomMealFormMode(),
      );
      emit(
        EditMealLoadedState(
          usesImperialUnits: config.usesImperialFoodUnits,
          formMode: mode,
        ),
      );
    });
  }

  /// Persist the user's form view preference so the next custom-meal entry
  /// opens in the same mode they last used (#232).
  Future<void> setFormMode(CustomMealFormMode mode) async {
    await _configRepository.setCustomMealFormMode(mode.name);
  }

  MealEntity createNewMealEntity(
    MealEntity oldMealEntity,
    String nameText,
    String brandsText,
    String mealQuantityText,
    String servingQuantityText,
    String baseQuantity,
    String? unitText,
    String kcalText,
    String carbsText,
    String fatText,
    String proteinText, {
    String? fiberText,
    String? saturatedFatText,
    String? sugarsText,
    String? sodiumText,
    String? calciumText,
    String? ironText,
    String? potassiumText,
    String? magnesiumText,
    String? vitaminDText,
    String? vitaminB12Text,
    String? dryResidueText,
    String? bicarbonateText,
    String? chlorideText,

    /// Full catalog form values keyed by budget nutrientId (vitaminK2,
    /// vitaminD3, iodine…), typed at the same base quantity as the
    /// other fields. Blank/absent keeps the old value, like the
    /// individual text fields above.
    Map<String, String>? nutrientTexts,
    Set<String>? estimatedIds,

    /// P1-01 chosen counting basis for a conflicting printed
    /// salt/sodium pair. Null preserves the old meal's choice
    /// (pruned by the catalog mapping if the pair no longer
    /// conflicts); the screen prompts before save when a
    /// conflicting pair has no choice yet.
    String? saltSodiumBasis,
    String? barcodeOverride,
    String? localImagePathOverride,
    bool clearLocalImagePath = false,
  }) {
    final double factorTo100g = factorTo100gFromBase(baseQuantity);

    double? multiplyIfNotNull(double? nutrimentValue) {
      return nutrimentValue != null ? nutrimentValue * factorTo100g : null;
    }

    final old = oldMealEntity.nutriments;
    // Catalog values: start from the old entity, override with typed
    // form values (scaled to per-100), then let the explicit legacy
    // text parameters below win for their fields.
    final catalogValues = nutrientValuesFromEntity(old);
    // fix26.1 P0-02: manual "<1"/"≤1" is a detection-limit
    // interval [0,upper), not unparsable text to discard.
    final lodIds = <String>{};
    final lodOpenIds = <String>{};
    double? parseTyped(String id, String? text) {
      if (text == null) return null;
      final lod = detectionLimitParse(text);
      if (lod != null) {
        lodIds.add(id);
        if (lod.open) lodOpenIds.add(id);
        return lod.upper;
      }
      return text.toDoubleOrNull();
    }

    if (nutrientTexts != null) {
      for (final entry in nutrientTexts.entries) {
        final parsed = parseTyped(entry.key, entry.value);
        if (parsed != null) {
          catalogValues[entry.key] = parsed * factorTo100g;
        } else if (entry.key.startsWith('fortifiedAmount:')) {
          // fix26.25: blank fortified field clears the
          // declaration instead of keeping a stale part.
          catalogValues[entry.key] = null;
        }
      }
    }
    void overrideCatalog(String id, String? text, double? oldValue) {
      final parsed = parseTyped(id, text);
      catalogValues[id] = parsed == null ? oldValue : parsed * factorTo100g;
    }

    overrideCatalog('sugars', sugarsText, old.sugars100);
    overrideCatalog('saturatedFat', saturatedFatText, old.saturatedFat100);
    overrideCatalog('fibre', fiberText, old.fiber100);
    overrideCatalog('sodium', sodiumText, old.sodium100);
    overrideCatalog('potassium', potassiumText, old.potassium100);
    overrideCatalog('magnesium', magnesiumText, old.magnesium100);
    overrideCatalog('calcium', calciumText, old.calcium100);
    overrideCatalog('iron', ironText, old.iron100);
    overrideCatalog('vitaminD', vitaminDText, old.vitaminD100);
    overrideCatalog('vitaminB12', vitaminB12Text, old.vitaminB12100);
    overrideCatalog('dryResidue', dryResidueText, old.dryResidue100);
    overrideCatalog('bicarbonate', bicarbonateText, old.bicarbonate100);
    overrideCatalog('chloride', chlorideText, old.chloride100);
    catalogValues['energy'] = multiplyIfNotNull(kcalText.toDoubleOrNull());
    catalogValues['carbohydrates'] = multiplyIfNotNull(
      carbsText.toDoubleOrNull(),
    );
    catalogValues['fat'] = multiplyIfNotNull(fatText.toDoubleOrNull());
    catalogValues['protein'] = multiplyIfNotNull(proteinText.toDoubleOrNull());
    // A typed D2/D3 with an untouched generic D field: recompute the
    // generic total from the split forms instead of keeping a stale
    // inherited total.
    if (vitaminDText?.toDoubleOrNull() == null &&
        nutrientTexts != null &&
        (nutrientTexts['vitaminD2']?.toDoubleOrNull() != null ||
            nutrientTexts['vitaminD3']?.toDoubleOrNull() != null)) {
      catalogValues['vitaminD'] = null;
    }
    // The grouped form's vitamin D parent field shows the TOTAL
    // (unspecified remainder + D2 + D3), but storage keeps only the
    // remainder and the adapter adds D2/D3 on top. Storing the form
    // total verbatim double-counted the split (D3 10 edited and
    // saved judged as 20; audit 2026-12-22 §12). Convert a typed
    // parent total back to the remainder here, mirroring
    // readNutrientControllers. Untouched fields (simple mode, legacy
    // callers) keep the stored remainder as-is. A typed parent
    // smaller than the split cannot contain it, so it is the
    // remainder itself and is kept, never dropped.
    final parentDTyped =
        vitaminDText?.toDoubleOrNull() != null ||
        nutrientTexts?['vitaminD']?.toDoubleOrNull() != null;
    if (parentDTyped && catalogValues['vitaminD'] != null) {
      final total = catalogValues['vitaminD']!;
      final split =
          (catalogValues['vitaminD2'] ?? 0) + (catalogValues['vitaminD3'] ?? 0);
      if (split > 0) {
        catalogValues['vitaminD'] = total > split
            ? total - split
            : total < split
            ? total
            : null;
      }
    }
    // Folate parent field shows the DFE TOTAL (food part +
    // 1.7 x synthetic); storage keeps the food part and the
    // adapter re-adds the synthetic part (BUILD-14). Deduct a
    // typed total back to the food part, mirroring
    // readNutrientControllers, or editing a supplement judged
    // its synthetic folate twice. Untouched fields keep the
    // stored food part as-is.
    final parentFolateTyped =
        nutrientTexts?['folateDFE']?.toDoubleOrNull() != null;
    if (parentFolateTyped && catalogValues['folateDFE'] != null) {
      final synthetic = catalogValues['folicAcidSynthetic'] ?? 0;
      final fortifiedG = catalogValues['folate5MthfFortified'] ?? 0;
      final supplementS = catalogValues['folate5MthfSupplement'] ?? 0;
      if (synthetic + fortifiedG + supplementS > 0) {
        catalogValues['folateDFE'] = folateFoodPartFromDfeTotal(
          catalogValues['folateDFE']!,
          synthetic,
          fortified5Mthf: fortifiedG,
          supplement5Mthf: supplementS,
        );
      }
    }
    // P1-01: salt and sodium are stored exactly as printed/
    // entered. A freshly typed twin no longer invalidates or
    // recomputes the other — counting derives a missing twin
    // and follows the chosen basis for a conflicting pair, so
    // neither original label value is ever overwritten here.
    var newMealNutriments = nutrimentsFromNutrientValues(
      catalogValues,
      base: old,
      estimatedIds: estimatedIds,
      // Untouched fields keep base markers (partial form);
      // typed fields use exactly the typed LOD set.
      lodIds: nutrientTexts == null && lodIds.isEmpty ? null : lodIds,
      lodOpenIds: nutrientTexts == null && lodIds.isEmpty
          ? null
          : lodOpenIds,
      saltSodiumBasis: saltSodiumBasis,
    );
    // Salt/sodium are one quantity in two units: an estimate mark on
    // either must cover both, or the unmarked twin is judged as
    // measured (audit 2026-12-22 §12). The catalog mapping prunes
    // marks per field, so link them on the built entity.
    // Explicit preformed vitamin A (typed in the form, or inherited
    // in extra from a food-library entry) is also stamped into
    // extra['vitaminAPreformed']: the legacy vitaminA100 slot alone
    // is RAE from OFF/FDC and must not be judged as preformed, so
    // the adapter needs this explicit marker (audit §6). The legacy
    // slot keeps the same value as a display mirror.
    final marks = {...?newMealNutriments.estimatedNutrientIds};
    if (marks.contains('salt') || marks.contains('sodium')) {
      marks.addAll(const ['salt', 'sodium']);
    }
    final extra = {...?newMealNutriments.extraNutrients100};
    final preformedTyped =
        nutrientTexts?['vitaminAPreformed']?.toDoubleOrNull() != null;
    final preformedInherited =
        old.extraNutrients100?.containsKey('vitaminAPreformed') ?? false;
    if (preformedTyped) {
      // The user explicitly entered/confirmed preformed in the
      // advanced form: any inherited RAE stamp no longer applies.
      extra.remove('vitaminATotalRAE');
    } else if (nutrientTexts == null &&
        oldMealEntity.source != MealSourceEntity.custom &&
        old.vitaminA100 != null &&
        !preformedInherited) {
      // Simple-mode edit of an OFF/FDC product: source flips to
      // custom below, but vitaminA100 is still total RAE, not
      // preformed. Stamp it so judgement keeps it out of the
      // preformed cap (GY 2026-12-24 audit residual).
      extra['vitaminATotalRAE'] = old.vitaminA100!;
    }
    if (preformedTyped || preformedInherited) {
      // Inherited-only (simple mode never showed the field): the
      // catalog value is the null legacy slot, so keep the extra
      // value rather than wiping the nutrient.
      final preformed =
          catalogValues['vitaminAPreformed'] ??
          old.extraNutrients100?['vitaminAPreformed'];
      if (preformed != null) {
        extra['vitaminAPreformed'] = preformed;
      } else {
        extra.remove('vitaminAPreformed');
      }
    }
    newMealNutriments = _withExtraAndMarks(
      newMealNutriments,
      extra.isEmpty ? null : extra,
      marks.isEmpty ? null : marks.toList(),
    );
    return MealEntity(
      // #167: a user-typed or scanned barcode wins over whatever came
      // from the originating OFF/FDC record, but only when the override
      // was actually supplied. Empty-string is treated as "clear" so a
      // user can erase a stored code by blanking the field.
      code: codeAfterEdit(
        oldMealEntity,
        barcodeOverride,
        newId: () => _clearedBarcodeId ??= IdGenerator.getUniqueID(),
      ),
      name: nameText.toStringOrNull(),
      brands: brandsText.toStringOrNull(),
      url: oldMealEntity.url,
      thumbnailImageUrl: oldMealEntity.thumbnailImageUrl,
      mainImageUrl: oldMealEntity.mainImageUrl,
      // P0-01 (fix14): a per-dose supplement keeps its dose basis
      // through editing — quantity 1 = 1 粒/片/份， unit is the dose
      // unit, never a blank serving that defaults to 100 g later.
      mealQuantity: perDoseUnitOf(oldMealEntity) != null
          ? '1'
          : mealQuantityText.toStringOrNull(),
      mealUnit: perDoseUnitOf(oldMealEntity) ?? unitText,
      servingQuantity: perDoseUnitOf(oldMealEntity) != null
          ? 1
          : servingQuantityText.toDoubleOrNull(),
      // The custom-meal form has a single unit selector shared by the meal
      // size and the serving size, so the serving unit is that selected unit
      // — not the serving *quantity* text, which used to land here and made
      // the meal-detail serving option read "Serving (50.0 50)" instead of
      // "Serving (50 g)" (#495).
      servingUnit: perDoseUnitOf(oldMealEntity) ?? unitText,
      servingSize: perDoseUnitOf(oldMealEntity) != null
          ? '1${perDoseUnitOf(oldMealEntity)}'
          : oldMealEntity.servingSize,
      nutriments: newMealNutriments,
      // Editing a scanned/searched product makes it the user's own
      // version: saved as a custom meal under the same barcode, so the
      // next scan of that barcode resolves to this supplemented copy
      // instead of the incomplete database record.
      source: MealSourceEntity.custom,
      detailed: true,
      // #64 follow-up: a freshly-picked local photo wins over what was
      // on the old entity; a clear flag means the user removed the
      // photo and the slug should be wiped from the saved meal.
      localImagePath: clearLocalImagePath
          ? null
          : (localImagePathOverride ?? oldMealEntity.localImagePath),
    );
  }

  /// Persist custom meal template so it appears in Recent Meals before first log (#267)
  ///
  /// [previous] is the meal as it was before the edit: its library entry is
  /// the one replaced, even when the edit changed the barcode or the name
  /// the meal is found by (#1403). When [previous] is in the library, the
  /// diary entries logged under its barcode or name move to the new one, in
  /// every profile, so they stay the meal's and deleting it removes them too
  /// (#1417). A [previous] the library does not hold — the placeholder a new
  /// meal starts from — has no entries, so nothing is searched.
  ///
  /// A favourite on it, in any profile, takes the edited version, and moves
  /// to its key when the edit changed its identity, so it stays starred
  /// (#1307). Another library entry that already had the new identity is
  /// dropped by the save; a favourite on it is keyed by that identity, so it
  /// now resolves to the edited meal, and a profile that starred both keeps
  /// one entry, starred at the earlier time.
  ///
  /// The entries move first, then the library entry is replaced, then the
  /// favourite moves. A failed entry move puts back what it moved, so the
  /// meal and its entries stay as they were. Once the library holds the
  /// edited meal the entries are not searched again, so a retry after a
  /// failed favourite move redoes only the save and the favourite move.
  ///
  /// Diary entries logged from this food follow the edited version
  /// even when its identity (barcode/name) is unchanged, so a
  /// correction (e.g. reclassifying a value as estimated) reaches
  /// already-logged records instead of only future ones.
  ///
  /// All three run as one step under the tracked-day lock, so no profile
  /// switch lands between them and swaps the intake or favourites box
  /// mid-way. Not tied to the profile the edit began on: the library is
  /// shared and the moves cover every profile, so a switch queued behind it
  /// just waits rather than dropping the user's save.
  /// With [asNewEntry] (GY 2026-12-22 23:21 final outcome): editing
  /// any existing food, from any path, saves a NEW own entry beside
  /// the original — the original stays (search ranks by completeness,
  /// original second, deletable by hand), no diary entries move, no
  /// favourite is rewritten. A code that would collide with an
  /// existing custom entry (same barcode / internal id / library
  /// identity) is recoded unique; a barcode collision keeps the
  /// barcode readable in the code ('custom:BARCODE:ID') so a
  /// scan still resolves to the most complete copy. Returns the
  /// entity actually saved, so callers sync/log that identity.
  Future<MealEntity> saveCustomMeal(
    MealEntity mealEntity, {
    MealEntity? previous,
    bool asNewEntry = false,
  }) async {
    if (asNewEntry) {
      var toSave = mealEntity;
      final existingCodes = _customMealDataSource
          .getAllCustomMeals()
          .map((m) => m.code)
          .toSet();
      final code = toSave.code;
      if (code == null ||
          code.startsWith('library:') ||
          existingCodes.contains(code)) {
        final fresh = IdGenerator.getUniqueID();
        toSave = mealWithCode(
          toSave,
          code != null && isBarcodeFormatValid(code)
              ? 'custom:$code:$fresh'
              : fresh,
        );
      }
      await withTrackedDayLock(() async {
        await _customMealDataSource.saveCustomMeal(
          MealDBO.fromMealEntity(toSave),
        );
      });
      return toSave;
    }
    final saved = MealDBO.fromMealEntity(mealEntity);
    final before = previous == null ? null : MealDBO.fromMealEntity(previous);
    await withTrackedDayLock(() async {
      final fromKey = before?.code ?? before?.name;
      final toKey = saved.code ?? saved.name;
      if (fromKey != null &&
          toKey != null &&
          _customMealDataSource.getAllCustomMeals().any(
            (meal) => (meal.code ?? meal.name) == fromKey,
          )) {
        await _intakeRepository.moveCustomMealInEveryProfile(
          fromMealKey: fromKey,
          toMeal: saved,
        );
      }
      await _customMealDataSource.saveCustomMeal(saved, previous: before);
      if (previous != null) {
        await _favouriteMealRepository.moveFavourite(previous, mealEntity);
      }
    });
    return mealEntity;
  }

  /// Rewrites the single diary entry [intakeId] so its meal snapshot is
  /// the edited [meal] (GY 2026-12-22: editing from a diary entry syncs
  /// that entry only — same-name history stays untouched). Amount, unit,
  /// meal slot and timestamp are kept; the day's TrackedDay calorie/macro
  /// totals are reconciled from the before/after diff. Returns false when
  /// the entry no longer exists.
  Future<bool> syncEditedMealToIntake({
    required String intakeId,
    required MealEntity meal,
  }) {
    return withTrackedDayLock(() async {
      final before = await _intakeRepository.getIntakeById(intakeId);
      if (before == null) return false;
      final after = IntakeEntity(
        id: before.id,
        unit: before.unit,
        amount: before.amount,
        type: before.type,
        meal: meal,
        dateTime: before.dateTime,
      );
      await _intakeRepository.upsertAllIntakeDBOs([
        IntakeDBO.fromIntakeEntity(after),
      ]);
      final addTrackedDay = _addTrackedDayUsecase;
      if (addTrackedDay != null) {
        final kcalDelta = after.totalKcal - before.totalKcal;
        if (kcalDelta > 0) {
          await addTrackedDay.addDayCaloriesTracked(after.dateTime, kcalDelta);
        } else if (kcalDelta < 0) {
          await addTrackedDay.removeDayCaloriesTracked(
            after.dateTime,
            -kcalDelta,
          );
        }
        final carbsDelta = after.totalCarbsGram - before.totalCarbsGram;
        final fatDelta = after.totalFatsGram - before.totalFatsGram;
        final proteinDelta = after.totalProteinsGram - before.totalProteinsGram;
        if (carbsDelta != 0 || fatDelta != 0 || proteinDelta != 0) {
          await addTrackedDay.addDayMacrosTracked(
            after.dateTime,
            carbsTracked: carbsDelta,
            fatTracked: fatDelta,
            proteinTracked: proteinDelta,
          );
        }
      }
      return true;
    });
  }
}

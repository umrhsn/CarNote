# Flutter Testing & QA — 3-Step Mandatory Gate

Before ANY task is called "done" (new feature, refactor, bug fix, UI tweak, new file, documentation sync, dependency bump), you MUST execute this 3-step QA gate in order. Zero warnings, zero errors, zero test failures are required for handoff.

Note: The native-build compilation check lives in a separate rule file `flutter-build-execution.md` (Step 0 of the overall 4-step final gate). This file covers Steps 1–3.

---

## Step 1 — Static Analysis: `flutter analyze` — Fix ALL Issues

### Run (Windows / PowerShell)
From the project root `c:\Users\pc\umrhsn\CarNote`:

```powershell
flutter.cmd analyze lib/src/features/consumables/presentation/pages/consumables_screen.dart lib/injection_container.dart test/features/consumables/...
```

For a full repository sweep (recommended after every batch of fixes):

```powershell
flutter.cmd analyze
```

### Lint baseline
- Rules declared in `analysis_options.yaml`.
- Lint package: `flutter_lints: ^6.0.0` (declared in `dev_dependencies` in pubspec.yaml).

### Block-completion severity
**INFO, WARNING, and ERROR ALL block task completion.** There is no "I'll fix later" pass.

### 9 Most Common Offenders and Their Fixes
| Lint / Pattern | Fix |
|---|---|
| Missing `const` constructors / const literals | Add `const` to the constructor or call site. |
| Unused imports | Delete the import line. |
| Dead code / unreachable code | Delete it. Do not comment out — remove. |
| Missing `@override` on overridden methods | Add `@override`. |
| Missing `key` on public widget constructors | Use `({super.key, required ...})` parameter syntax. |
| `BuildContext` used after an async gap | Prepend the post-async usage with: `if (!mounted) return;`. |
| `print(...)` for console output | Replace with `debugPrint(...)` only, or delete entirely. |
| Implicit dynamic / weak typing | Replace `var` / `dynamic` with concrete inferred types where available. |
| Design-System / Clean-Architecture violations the analyzer can't see (hardcoded colors, dimension literals, GetIt in UI, Hive imports in UI) | Catch these manually using the checklists in `flutter-design-system.md` and `flutter-clean-arch.md`. |

### Re-run policy
Re-`flutter analyze` after EVERY batch of fixes. Repeat until modified files show 0 issues.
- If the full repository has pre-existing legacy issues unrelated to your change set, explicitly document that the change's delta is 0 new issues and existing issues are not worsened.

---

## Step 2 — Unit Testing — Business Logic / Cubit State / UseCases

### When this step is triggered
Run (write or update tests) if ANY of the following was touched:
1. Any Cubit method, public API, or state emission logic in a `*_cubit.dart` file:
   - `car_cubit.dart` / `consumable_cubit.dart` / `locale_cubit.dart` / `info_cubit.dart` / `my_cars_cubit.dart` (plus any future Cubits).
2. The `call()` method of any UseCase:
   - `get_car_use_case.dart`, `save_car_use_case.dart`, `add_consumable_use_case.dart`, `get_consumables_use_case.dart`, `remove_consumable_use_case.dart`, `remove_all_consumables_use_case.dart` (plus any future UseCases).
3. A Repository implementation or a DataSource (any Hive or SharedPreferences read/write path).
4. A pure-Dart logic helper:
   - `form_validation.dart`, `validation_item.dart`, `thousand_separator_input_formatter.dart`, `title_case_input_formatter.dart`, `string_helper.dart` extensions, or Cubit status predicates like `isNormalText` / `isWarningText` / `isErrorText`.

### Test layout convention
Tests mirror `lib/src/` under the `test/` directory. If a corresponding test file doesn't exist, **create it** — do not defer to a "later PR."

Examples:
```
test/
  core/
    extensions/
      string_helper_test.dart
    utils/
      form_validation_test.dart
  features/
    consumables/
      domain/
        use_cases/
          add_consumable_use_case_test.dart
          get_consumables_use_case_test.dart
      presentation/
        cubit/
          consumable_cubit_test.dart
    car_info/
      domain/
        use_cases/
          save_car_use_case_test.dart
      presentation/
        cubit/
          car_cubit_test.dart
```

### Stubbing / mocking dependencies
- **Repositories** → implement `MockConsumableRepository implements ConsumableRepository` (or use `Mocktail`/`Mockito` style if added later; plain-Dart `Mock` classes that override return values are acceptable today).
- **DataSources / DatabaseService / SharedPreferences / NotificationServiceImpl / FileServiceImpl** → stub or mock.
- **Hive in unit tests**: two strategies (pick one per test file, be consistent):
  1. **In-memory Hive (real Hive, no disk)** — `Hive.init(Directory.systemTemp.path)` in `setUpAll()`, register the same adapters production uses, then run reads/writes against a temp path. Cleanup in `tearDownAll()`.
  2. **Stub LocalDataSource** (preferred for pure UseCase/Cubit tests) → bypass real Hive entirely and inject a stubbed LocalDataSource into the Repository impl under test.

### Cubit unit tests MUST cover 4 buckets
1. **`initialState`** — verify the Cubit is constructed with the correct default state and no unexpected emits happen until a method is called.
2. **Happy-path public method emits** — each public method emits states in the EXACT expected order (e.g., `CarLoading()` → `CarLoaded(car)`), with every emitted state's fields having the correct values. Use `blocTest` / `expectLater` as appropriate.
3. **Failure-path state** — mock the UseCase to return `Left(Failure)` and verify the Cubit emits the correct failure state, mapping the Failure to the user-facing message the same way the production code does.
4. **Edge cases** — empty list results, null input values, Hive read failures, duplicate adds, integer overflow on odometer-like ints, `lengthLimit4/7/9` input-limit boundary values.

### UseCase unit tests MUST cover 3 buckets
1. **Happy path** — mocked Repository returns `Right(T)` → UseCase returns the same `Right(T)`.
2. **Failure paths** — mocked Repository returns `Left(LocalDatabaseFailure())` / `Left(CacheFailure())` / etc. → UseCase returns the identical `Left(Failure)`.
3. **Parameter validation** (if the UseCase validates its input before calling the repo) — e.g., SaveCar: non-empty car type, 4-digit model year, non-negative current kilometer reading.

### Commands (Windows / PowerShell)
Full suite:
```powershell
flutter.cmd test
```

Scoped (e.g. only Consumables feature):
```powershell
flutter.cmd test test/features/consumables
```

### Completion bar
- 100% of the tests in the affected area pass.
- No skipped new tests without a short inline comment justifying the skip.

---

## Step 3 — Widget Testing — UI Changes

### When this step is triggered
Run if ANY presentation-layer file was modified (feature screen, feature widget, shared core widget):
- `lib/src/features/*/presentation/pages/*.dart`
- `lib/src/features/*/presentation/widgets/*.dart`
- `lib/src/core/widgets/**/*.dart` (core widgets like AnimatedButton, CustomTextFormField, TitleText, BannerAdWidget, etc.)

### 3A — Existing widget tests MUST still pass
Re-run the full suite (Step 2 command covers widget tests too — unit and widget tests are in the same `test/` tree and use the same runner). Current default smoke test is `test/widget_test.dart`.

As additional widget tests are added under:
- `test/features/*/presentation/pages/*_test.dart`
- `test/core/widgets/*_test.dart`

the full suite must remain GREEN. If any existing widget test now fails, fix it before handoff — do not silence, comment out, or skip it without inline justification.

### 3B — New key UI elements MUST have new widget tests
For any UI change that introduces new key elements, verify:

| Widget Test Case | How to verify |
|---|---|
| Presence of key interactive widgets | `expect(find.byType(AnimatedButton), findsOneWidget)` — same for TitleText, CustomTextFormField, ConsumableNameTextField, WarningDialog, etc. |
| Cubit state → rendered UI | Pump the screen with a mocked Cubit, emit `CarLoaded(car)`, then `expect(find.text(car.type.toString()), findsOneWidget)` (via AppStrings/localized helpers, not hardcoded strings — see Design System rule §5). |
| Tap → Cubit method invoked | `await tester.tap(saveBtn)`, then verify the mock Cubit's `.save(...)` method was called with the expected arguments, or assert the state transitioned correctly. |
| Empty state illustration | Mock a state with 0 consumables, verify AssetManager's `nothing_here.png` illustration path renders (e.g., `find.image(AssetImage(AssetManager.nothingHere))` or equivalent `find.byKey`). |

### 3C — Widget test boilerplate MUST include (to avoid false failures)
Because this project uses localization + flutter_screenutil + GetIt/Cubit DI, widget tests that omit these will throw. Wrap every screen/WidgetTester pump with:

1. **Localization wrapping** — MaterialApp containing:
   - `localizationsDelegates: AppLocalizationsSetup.delegates`
   - `supportedLocales: AppLocalizationsSetup.supportedLocales`
   - `locale: const Locale('en')` (or whichever locale you're testing)
   
   Otherwise any `AppStrings.btnContinue(context)` call will null-assert on `AppLocalizations.of(context)!` and crash.

2. **ScreenUtil wrapping** — `ScreenUtilInit(designSize: const Size(360, 690), builder: ...)` or equivalent because production uses flutter_screenutil and every `.sp` / `.w` / `.h` extension will throw if ScreenUtil is uninitialized.

3. **DI / Cubit wiring** — CHOOSE ONE:
   - **(A)** `setUpAll(() => initGetIt(testing: true))` with mocked repositories registered via `pushScope` / overrides, and wrap the screen in `BlocProvider<XCubit>.value(sl<XCubit>())`.
   - **(B)** OR (preferred for simple one-screen tests): skip `initGetIt` and wrap with `BlocProvider<XCubit>.value(mockCubit)`, where `mockCubit` is a hand-created Cubit with mocked UseCases. Avoids hitting real Hive/SharedPreferences.

### Commands
Same as Step 2 — widget and unit tests run together:
```powershell
flutter.cmd test
```

---

## Overall 3-Step Handoff Checklist (Steps 1–3)
Before you combine with the build-gate file's final checklist, verify:
- [ ] Static analysis (Step 1): `flutter.cmd analyze` clean on changed files; 0 INFO / 0 WARNING / 0 ERROR. Full-repo sweep shows 0 regressions.
- [ ] Unit tests (Step 2): Every affected Cubit + UseCase + logic helper test file exists, all pass at 100%, no new skips without comment.
- [ ] Widget tests (Step 3): Existing widget tests still GREEN. New key UI elements covered (presence, state→UI, tap→Cubit, empty state). ScreenUtil and localization boilerplate included in every new widget test to avoid crashes.
- [ ] Design System + Clean Architecture respected: Use the checklists in `flutter-design-system.md` and `flutter-clean-arch.md` to confirm no layer violations or literals slipped through.

# Flutter Clean Architecture — UI Strictness Rules

Applies to every file under `lib/src/features/*/presentation/` and `lib/src/core/widgets/`.

---

## 1. Forbidden in UI Files (Hard Blockers — NEVER Write These)

Crossing any of these boundaries is a Clean Architecture violation. Fix it before passing code review / handoff.

| ❌ Forbidden | Why |
|---|---|
| **Business logic / data-mutation logic** | Decisions about what should happen to domain data belong in UseCases and Cubits, not in the widget tree. |
| **GetIt / service locators (`di.sl<>()` / `sl<>` / `GetIt.instance`) — NOT EVEN to fetch a Cubit** | Widgets get their Cubit from the already-provided `BlocProvider` in the tree. If missing, inject `BlocProvider.value(sl<XCubit>())` at route/app/bootstrap — never inside a widget file. |
| **Hive / DB queries or Hive imports** | All persistence lives in `*DataSource` → `*RepositoryImpl` → `UseCase` → `Cubit`. Widgets only see the final emitted state. |
| **UseCase calls** | Widgets never talk to UseCases directly. UseCases are constructor-injected into Cubits via `injection_container.dart`. |
| Imports of: `*DataSource`, `*Repository` (interface or implementation), any `*Service` (DatabaseService / FileServiceImpl / NotificationServiceImpl / etc.), `dartz` `Either`, `injection_container.dart` | These are Domain/Data/Core layers. Widget imports must only expose Presentation-level stuff (Flutter SDK, localization, themes, core widgets, feature's own Cubit+State, feature's read-only Domain entities). |
| **`setState()` mutating domain state** (car details, consumable list items, locale, dashboard search results, notification settings, etc.) | Domain state changes go ONLY through a Cubit method. `setState()` only for ephemeral UI flags: `isEditing`, tab index, expansion/collapse, which `FocusNode` has focus, `TextEditingController` typed value before the user submits it. |

---

## 2. Allowed State Sources — Cubit-Only Consumption

Every feature UI screen belongs to exactly ONE feature module. Its state comes from exactly ONE Cubit. Use the mapping below + its accessor patterns:

| Feature Module | Cubit (and this codebase's convenience getter) |
|---|---|
| Intro / Onboarding / Locale switcher | **LocaleCubit** |
| Car Info (type / modelYear / currentKm) | **CarCubit** via `CarCubit.get(context)` |
| Consumables (list / save / reorder / add / remove) | **ConsumableCubit** via `ConsumableCubit.get(context)` |
| Dashboard Info / Warning Lights grid + search | **InfoCubit** |
| My Cars multi-vehicle roster | **MyCarsCubit** |

Allowed mechanisms (pick whichever matches existing screens in the feature):
- `BlocBuilder<XCubit, XState>(builder: (context, state) { ... })` — render UI from state.
- `BlocConsumer<XCubit, XState>(listener: ..., builder: ...)` — navigate / show toast on state change + build.
- `XCubit.get(context)` — existing convenience pattern in this codebase (prefer this over the generic patterns if the feature already uses it).
- `context.read<XCubit>()` or `context.watch<XCubit>()` — in `onPressed` / inside `build()` respectively.
- `BlocProvider.of<XCubit>(context, listen: false)` — legacy equivalent of `context.read`.

Exception: Flutter framework state (`MediaQuery`, `Theme.of`, `Localizations.of`, `DefaultAssetBundle`, `ScaffoldMessenger`) is always allowed.

---

## 3. User Action Handlers — 3 Things Only

Every `onPressed`, `onChanged`, `onSubmitted`, `onTap`, swipe handler, etc. may contain ONLY ONE of the following:
1. **(a)** A call to a **single public method on the Cubit** (Save / Load / Delete / Reset / Reorder / Add / Search / UpdateName / ChangeLang — these are Cubit methods, NEVER inline closures).
2. **(b)** `Navigator.pushNamed(context, Routes.xxx)` / `Navigator.pop(context)` / `pushReplacementNamed` / `pushNamedAndRemoveUntil` — always with a `Routes.<name>` constant (see Routing rule below).
3. **(c)** Trivial ephemeral UI-only `setState(() => _flag = !_flag)`.

If you find yourself writing `onPressed: () async { ... }` containing more than the three patterns above (e.g. `.then()` chains, `async`/`await` on persistence, branching logic) — STOP. Rework the flow so it collapses into (a) a Cubit method that does the work and emits new state, or (b)/(c) as appropriate.

---

## 4. TextEditingController Convention (Matches Existing Project Pattern)

- **Hydrate / populate initial values:** Do this in the Cubit, or in screen `initState` by reading the *current Cubit state*. Never call a UseCase directly from a widget to hydrate controllers.
- **Submit values:** Always `cubit.saveX(controller.text)`. The Cubit → UseCase → Repository → DataSource flow handles persistence + state emission.
- The `ConsumablesScreen` and `CarInfoScreen` already demonstrate this. Follow them exactly.

---

## 5. Routing — Named Routes Only

- Always: `Navigator.pushNamed(context, Routes.<name>)` (and friends).
- Route constants are declared in `lib/src/config/routes/app_routes.dart` (`Routes` class).
- Cross-reference `architecture.json.modules[*].basePath` for the matching module.
- **Never inline a string route name** in any widget file.

---

## 6. Domain / Data Layer Boundary (Apply When Writing Domain Code)

Rule applies to files under `lib/src/features/*/domain/`:
- Domain entities (e.g. `Car`, `Consumable`, `DashboardItem`, `CarListItem`, `OnboardingPage`) are **plain Dart objects**.
- **NO Hive annotations** on Domain entities. **NO data-layer imports** in Domain files.
- Mapping between the two worlds uses:
  - `<X>Model.fromEntity(Entity e)` (Domain → Data)
  - `<X>Model.toEntity()` (Data → Domain)
- Hive `@HiveType(typeId: N)` / `@HiveField(N)` annotations belong ONLY on the data-layer Models in `features/*/data/models/`.

---

## 7. BOUNDARY CHECK — New Data or New User Actions → ASK THE USER FIRST (Do NOT Implement Silently)

If a UI change requires **ANY** of the following:
1. A new data field that is **NOT** already on a Domain entity (see list above).
2. A new user action (button, swipe, form submit, drag-to-reorder confirmation, new dialog action) that does **NOT** already have a matching public method on the Cubit.
3. An existing Cubit method that needs to **return or produce new data** the Cubit does not currently expose in its state.

**STOP. EXPLICITLY ASK THE USER BEFORE WRITING ANY CODE. Use this exact script (fill in the blanks):**

> *"This UI change requires [X new data field(s) OR Y new user action]. Should I update the Domain layer (add new UseCase + update Entity + Repository interface) and Data layer (update Model + Repository impl + DataSource + new Hive persistence method if needed) FIRST, before updating the widgets?"*

Do NOT add temporary workarounds: no inline `Hive.box(...)` calls, no `SharedPreferences.getInstance()` reads inside `StatefulWidget` methods, no `.then()` chains that do persistence, no direct UseCase invocations from UI. Each of these violates Clean Architecture and must be caught by this boundary check.

---

## 8. Imports Verification Checklist (Apply Before Saying UI Work Is "Done")

- ✅ Imports in the UI file are restricted to:
  1. Flutter SDK (`flutter/material.dart` / `flutter/widgets.dart` etc.)
  2. App localization (`AppLocalizations`, `app_strings.dart`, `app_texts.dart`, context translation helpers)
  3. Theme files (`AppTheme`, `AppColors`, `AppDimens`, `AppNums`, `AppInputBorders`)
  4. Reusable core widgets (`lib/src/core/widgets/*` + subfolders)
  5. **Exactly one Cubit file** + its State file (the Cubit for this feature)
  6. Domain entities (ONLY to *read* state / destructure — never to construct, never to mutate fields)
- ✅ Forbidden imports (listed in §1) are **completely absent** from the widget file.
- ✅ Every user action handler collapses into exactly (a) single Cubit method, (b) named-route navigation, or (c) ephemeral UI setState.
- ✅ Any Cubit method you invoked actually **exists on the Cubit class**, is constructor-injected with UseCases only, and is registered in `injection_container.dart` via GetIt.

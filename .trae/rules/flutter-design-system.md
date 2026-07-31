# Flutter Design System — No Hardcoding in UI (EVER)

Every Flutter UI update MUST use the existing CarNote design system. Zero inline literals in feature screens, feature widgets, or shared core widgets. If the design system genuinely lacks a value you need, either pick the closest existing value OR add the missing constant/helper to the correct file FIRST — then use it. Never hardcode the literal.

---

## 1. Colors — Exclusively `AppColors` in UI

### Source of truth
`lib/src/core/utils/app_colors.dart` — `AppColors` class + context-aware `get*Color(BuildContext)` helpers (light/dark modes handled automatically).

### Key tokens (use these; see file for the complete list)
- Primary accents: `AppColors.primaryLight` / `primaryDark` → `0xff007BFF` / `0xff4A90E2`.
- Scaffold: `scaffoldBackgroundLight` (`0xffF5F7FA`) / `scaffoldBackgroundDark` (`0xff0F172A`).
- Cards: `cardLight` / `cardDark` plus semantic variants `cardErrorLight/Dark`, `cardWarningLight/Dark`, `cardSuccessLight/Dark`.
- Semantic status colors: `errorLight/Dark`, `_warningLight/_warningDark`, `successLight/Dark`, `hintLight/Dark` — accessed via `AppColors.getErrorColor(context)`, `getWarningColor(context)`, `getSuccessColor(context)`, `getHintColor(context)`.
- TextFields: `getTextFieldFillLight/Dark`, `getTextFieldBorderAndLabel(context)`, `getTextFieldBorderAndLabelFocused(context)`, `getValidatingTextColor(...)`, `getCardConsumableItemColor(...)`, and related indexed helpers.
- Buttons: `getBtnDisabledForeground/Background(context)` plus light/dark variants.
- Icons: `getIconColor(context)`, `icon` shade.

### Strict prohibition in feature/presentation files (and core widgets)
- ❌ `Colors.blue`, `Colors.black`, `Colors.white`, `Colors.grey.shade300`, `Color(0xffDEADBEEF)`, or any literal color construction.
- ❌ `someColor.withOpacity(0.5)` in UI — if a variant is missing, add a `getXxxWithOpacity(BuildContext)` helper in `AppColors` first.

### Exceptions (where raw colors ARE allowed)
- ✅ Inside `app_colors.dart` itself (where the palette is defined).
- ✅ Inside theme widget files in `lib/src/config/themes/` (and `app_theme.dart`) where the central ThemeData is built.

---

## 2. Paddings / Gaps / Dimensions / Radii / Elevations — Exclusively `AppDimens`

### Source of truth
`lib/src/core/utils/app_dimens.dart` — `AppDimens` class (also imports `flutter_screenutil` for `.sp` / `.w` / `.h` extensions).

### Tokens
| Purpose | Tokens |
|---|---|
| Paddings (EdgeInsets literals) | `padding5`, `padding8`, `padding10`, `padding15`, `padding20`, `padding30` — use with `EdgeInsets.all(AppDimens.paddingX)` / `.symmetric(...)` / `.only(...)`. |
| SizedBox gaps | `sizedBox8`, `sizedBox10`, `sizedBox15`, `sizedBox20`, `sizedBox30`, `sizedBox100`. Write `SizedBox(height: AppDimens.sizedBox15)` — never `SizedBox(height: 15)`. |
| Flex values | `flex30`, `flex1000`. |
| Text style sizes (screenutil) | `displayLarge 96.sp` down to `labelSmall 7.sp` — matches Material naming (`headline*`, `title*`, `body*`, `label*`). |
| Icon / TextField / Button sizes | `iconSize50`, `textFieldWidth(context)`, `elevatedButtonHeight 60`, `elevatedButtonElevation 3`. |
| Image sizes | `imageHeight90`. |
| Border radii | `borderRadius10`, `borderRadius15`, `borderRadius30` — use `BorderRadius.circular(AppDimens.borderRadius15)`. |
| AppBar heights | `appBarHeight80`, `appBarHeight140`. |
| Raw font sizes (absolute) | `fontSize12`, `fontSize15`, `fontSize20`. |

### Strict prohibition
- ❌ Any bare numeric literal for padding, SizedBox height/width, borderRadius, fontSize, elevation, icon size, flex, or image dimensions inside a presentation file.

---

## 3. Numeric Constants (Animations / Durations / Input Lengths / Opacities) — Exclusively `AppNums`

### Source of truth
`lib/src/core/utils/app_nums.dart` — `AppNums` class.

### Tokens
| Category | Tokens |
|---|---|
| Animation tweens | `animationSplashBegin 1.0`, `animationSplashEnd 0.2`, `tweenBegin 1.0`, `tweenEnd 0.9`. |
| Text input length limits (matching `inputFormatters: [LengthLimitingTextInputFormatter(...)]`) | `lengthLimit4` (model year), `lengthLimit7` (change interval), `lengthLimit9` (current kilometer / last changed fields). |
| Durations (ms or sec — use exact token; context clarifies unit) | `durationForwardButtonAnimation 150` (ms), `durationReverseButtonAnimation 200` (ms), `durationSplashDelay 0` (sec), `durationOnboarding 5` (sec), `durationCardAnimation 375` (ms), `durationToastShort 2` (sec), `durationToastLong 7` (sec), `durationTutorialDelay 1` (sec). |
| Opacities & filters | `tutorialOpacityShadow 0.5`, `tutorialImageFilterSigmaX/Y 8`. |

### Strict prohibition
- ❌ `Duration(milliseconds: 300)`, `LengthLimitingTextInputFormatter(7)`, `Opacity(opacity: 0.5)`, or any numeric literals that should come from `AppNums`.

---

## 4. Typography & Themes — `AppTheme` + `TitleText`

### Source of truth
Central theming lives in `lib/src/config/themes/`:
- `app_theme.dart` — main light/dark theme assembly.
- `themes/widgets/` — granular widget-level themes: `app_bar_themes.dart`, `button_themes.dart`, `card_themes.dart`, `dialog_themes.dart`, `icon_themes.dart`, `scrollbar_theme.dart`, `text_field_theme.dart`, `text_themes.dart`.
- `themes/system/system_overlay_style.dart` — SystemChrome overlay styling.

### Headline rule
- For any headline, page title, section title: **USE THE EXISTING `TitleText` WIDGET** from `lib/src/core/widgets/texts/title_text.dart`.
- ❌ Never: `Text('My Headline', style: Theme.of(context).textTheme.titleLarge!.copyWith(fontSize: 24, fontWeight: FontWeight.bold, ...))` — if TitleText can't express the variation, extend TitleText first, then use it.

### Body text rule
- Body / subtitle / label text prefer: `Theme.of(context).textTheme.bodyMedium` / `bodyLarge` / `labelLarge` (or other tokens as appropriate).
- ❌ Never: `Text('...', style: TextStyle(fontSize: 14, color: Colors.black))`. See §1 for colors and §2 for font sizes.

---

## 5. User-Visible Strings — Bilingual (AR/EN) Pipeline Only

### Source of truth
- `lib/src/core/utils/app_strings.dart` → `AppStrings` class (wraps AppLocalizations for common buttons + app metadata).
- `lib/src/core/utils/app_texts.dart` → `AppTexts` (helper text widgets including validating-colored status text like `getRemainingKmValidatingText`).
- Underlying key storage: `AppKeys.app_*` constants in `lib/src/core/utils/app_keys.dart` mapped to `lang/ar.json` and `lang/en.json`.

### Workflow for a new string
1. Add the translation key + values to BOTH `lang/en.json` and `lang/ar.json` (keep them in sync — never update only one).
2. Add a static const key to `AppKeys` if a new app-level key is needed.
3. Add a wrapper helper to `AppStrings` (or `AppTexts` if it's a Text widget variant) that reads via `AppLocalizations.of(context)!.translate(key)`.
4. Use `AppStrings.newHelper(context)` in UI.

### Strict prohibition
- ❌ `Text('Save')`, `Text('تم الحفظ')`, or ANY bare user-visible string in any file.
- ❌ Even in tests: prefer routing through the helpers so localization regressions are caught.

---

## 6. Asset Paths — Exclusively `AssetManager`

### Source of truth
`lib/src/core/utils/asset_manager.dart` — `AssetManager` class + top-level path constants:
- Base paths: `imgPath = 'assets/images'`, `dashboardLightsPath`, `warningPath`, `advisoryPath`, `infoPath`, `onboardingPath`.
- Asset refs: `AssetManager.icon`, `AssetManager.nothingHere`, `AssetManager.ar` / `AssetManager.en` (locale flags), 12-variant `AssetManager.onboarding[index]` (AR/EN × Light/Dark × 4 slides).
- Helper: `AssetManager.splashImage()` (height 150 pre-wrapped).

### Dashboard warning-light grid assets
Use the path constants (`warningPath`, `advisoryPath`, `infoPath`) + file names when building the grid in the Dashboard Info feature — don't re-declare `'assets/images/dashboard_lights/...'` inline.

### Strict prohibition
- ❌ `Image.asset('assets/images/icon.png')` or any inline `'assets/...'` string path.

---

## 7. Core Widgets — Reuse, Don't Rewrite Raw Material Widgets

Do NOT write raw `ElevatedButton`, `OutlinedButton`, `TextButton`, `TextFormField`, `TextField`, or headline `Text` in feature pages. Reuse the existing core widgets from `lib/src/core/widgets/` by category:

| Need | Core widget(s) to use | Path |
|---|---|---|
| Primary full-width action button (Save / Continue / Submit) with press-scale animation | `AnimatedButton` | `core/widgets/buttons/animated_button.dart` |
| Button with leading or trailing icon + label + animation | `AnimatedButtonWithIcon` | `core/widgets/buttons/animated_button_with_icon.dart` |
| Square icon-only button with animation | `AnimatedIconButton` | `core/widgets/buttons/animated_icon_button.dart` |
| Default TextFormField (validation + AppInputBorders wired) | `CustomTextFormField` | `core/widgets/text_fields/custom_text_form_field.dart` |
| Consumable name input (Consumables feature-specific behavior) | `ConsumableNameTextField` | `core/widgets/text_fields/consumable_name_text_field.dart` |
| Headline / page title / section title (see §4) | `TitleText` | `core/widgets/texts/title_text.dart` |
| Destructive confirmation / important confirm dialog | `WarningDialog` | `core/widgets/dialogs/warning_dialog.dart` |
| Loading / progress indicator | `CustomProgressIndicator` | `core/widgets/indicators/custom_progress_indictor.dart` (note: existing spelling) |
| App logo display | `LogoWidget` | `core/widgets/logo/logo_widget.dart` |
| AdMob banner ad placement (KEEP ADS IN THIS WIDGET ONLY — never inline) | `BannerAdWidget` | `core/widgets/ads/banner_ad_widget.dart` |

### Extension rule for genuinely new components
If the UI truly cannot be expressed by the widgets above AND cannot be expressed by tuning parameters (e.g., a completely new button style that doesn't map to AnimatedButton), **add the new core widget under `lib/src/core/widgets/<category>/<name>.dart` following the existing style FIRST**, then use it in feature pages. DO NOT inline a raw Material widget in a feature screen.

---

## 8. Form Borders & Input Styling — Exclusively `AppInputBorders`

### Source of truth
`lib/src/core/utils/app_input_borders.dart` — `AppInputBorders` class.

### Border helpers
- Idle / unfocused: `getDefaultBorder(context)` → hint color, 1.2 px width.
- Focused: `getFocusedBorder(context)` → primary blue, 2.0 px width.
- Validation error: `getErrorBorder(context)` → error red, 2.0 px.
- Warning state: `getWarningBorder(context)` → warning orange/yellow, 2.0 px.
- Indexed / ConsumableCubit-state-aware variants (these automatically pick error/focused/default based on current validation state):
  - `getLastChangedAndChangeIntervalFocusedBorderIndexed(...)` / `EnabledBorderIndexed(...)`
  - `getLastChangedAndChangeIntervalFocusedBorder(...)` / `EnabledBorder(...)`
  - `getRemainingKmDisabledBorder(...)` (disabled but colored based on warning/error status).

### Strict prohibition
- ❌ Any inline `OutlineInputBorder(borderSide: BorderSide(color: Colors.blue, width: 2))` in feature files. Use `AppInputBorders.getXxxBorder(context)` always.

---

## 9. Design System Pre-Completion Verification Checklist

Run this mental checklist on every UI change before handing it off. Every item must be ✅:

- ✅ No `Color(0x...)` or `Colors.*` literals in any feature/presentation file outside `AppColors` + theme widgets. Every color comes from `AppColors.*`.
- ✅ All padding, SizedBox height/width, borderRadius, fontSize, elevation, animation duration, input-length numeric literals come from `AppDimens.*` or `AppNums.*`. No bare numbers.
- ✅ No bare user-visible strings anywhere. Every string flows through `AppStrings` / `AppTexts` / AppLocalizations with both `lang/en.json` AND `lang/ar.json` in sync.
- ✅ No bare asset paths. Every image/icon reference uses `AssetManager.*` constants or helpers.
- ✅ Buttons / text fields / headlines use the core widgets (AnimatedButton family, CustomTextFormField or ConsumableNameTextField, TitleText). No raw `ElevatedButton`, `TextFormField`, or headline `Text` in feature pages.
- ✅ All input decorations' borders use `AppInputBorders` helpers. No inline `OutlineInputBorder(...)` in feature files.

# Flutter Build & Native Execution — Step 0 Compilation Gate

This rule file defines Step 0 of the overall 4-step Mandatory QA Gate: **the Flutter application must compile and run successfully, producing a native build artifact with zero fatal errors, BEFORE any analysis, unit-test, or widget-test step is considered complete.**

Native build errors (Gradle, Kotlin/JDK version mismatch, CocoaPods, manifest merge, NDK, R8 shrinker) are not "someone else's problem" — they must be actively debugged and fixed as part of the task. No task is considered "done" until the terminal outputs a successful build.

---

## 0. Overall Principle: Step 0 Runs FIRST

Recommended execution order (see project_memory.md § "MANDATORY QA GATE"):
1. **Step 0 → Compile & Build (this file).** If this fails, STOP — analysis/tests against code that doesn't compile is meaningless. Fix all native build errors until a success output appears.
2. Step 1 → Static Analysis (`flutter analyze` — defined in `flutter-testing-qa.md`)
3. Step 2 → Unit Testing (Cubits, UseCases, pure logic)
4. Step 3 → Widget Testing (presentation files)

---

## 1. Primary Command — Must Produce Success Output

### Android (current platform — Windows / PowerShell)
From project root `c:\Users\pc\umrhsn\CarNote`:

```powershell
flutter.cmd build apk --debug
```

Save the full terminal output so the success line is verifiable.

### Success criteria (MUST all be true)
- Final output contains a line equivalent to: `✓ Built build\app\outputs\flutter-apk\app-debug.apk` (or UNIX path equivalent).
- Process / shell exit code is `0`.
- No lines with level `ERROR` or `FATAL` in the Gradle / Kotlin / Manifest / R8 output stack. (Warnings are acceptable only if they pre-existed on a clean baseline; newly introduced warnings must still be triaged.)
- No build crashes caused by `Out of Memory`, `java.lang.OutOfMemoryError`, or `StackOverflowError`.
- On Gradle tasks: `:app:assembleDebug` (or `assembleRelease` if building release) finishes with status `SUCCESS`, not `FAILED`.

### Optional — Live run verification (if emulator / physical device connected)
```powershell
flutter.cmd run --debug --no-pub
```
- Kill the process after the `Application started.` line appears in the log, confirming no launch-time crashes, no `MissingPluginException`, and no `VerifyError` / `NoSuchMethodError` from a classpath conflict on boot.

### iOS (macOS only — not available on current Windows host)
```
flutter build ios --no-codesign --debug
```
Success = Xcode build step returns exit code 0 with `Built ... .app`.

---

## 2. On-the-Go Fixing of Native Build Errors — Active Debugging Required

Whenever Step 1 (the build command above) fails, DO NOT tell the user "there is a Gradle/CocoaPods error" and stop. You MUST debug and fix it. The following sections cover the most common failure classes, which files to edit, and the current baseline to preserve (only deviate from baseline when a dependency forces you to):

---

### 2A. Gradle / AGP / Kotlin / JDK Version Mismatch
Symptoms include:
- `This version of the Android Gradle Plugin requires Java 17 to run. You are currently using Java 11.`
- `'compileReleaseKotlin' task (or similar) has a classpath conflict with Kotlin stdlib.`
- Gradle distribution hash mismatch / corrupt wrapper.
- `NDK 27.0.12077973 is not installed` (current pinned NDK).

#### Files to edit (apply changes in this order, then re-build)
| File | What it controls |
|---|---|
| `android/build.gradle.kts` | Global repositories, root/subproject build dir location, clean task. `allprojects { repositories { google() mavenCentral() } }`. |
| `android/app/build.gradle.kts` | Plugin block: `com.android.application`, `kotlin-android`, `dev.flutter.flutter-gradle-plugin`. `android { namespace, compileSdk, ndkVersion, compileOptions sourceCompatibility/targetCompatibility, kotlinOptions.jvmTarget, defaultConfig { applicationId, minSdk, targetSdk, versionCode, versionName }, signingConfigs, buildTypes }`. `dependencies { kotlin-stdlib, com.google.android.material }`. |
| `android/gradle.properties` | JVM heap args, AndroidX + Jetifier flags, Flutter-migrator `builtInKotlin` and `newDsl` flags. |
| `android/settings.gradle.kts` | Flutter Gradle Plugin version resolution, `includeBuild` for Flutter SDK's `packages/flutter_tools/gradle` plugin. Resolve expected plugin version via `flutter doctor -v`. |
| `android/gradle/wrapper/gradle-wrapper.properties` | Gradle distribution URL + SHA-256 hash. MUST be compatible with the AGP version declared in settings / build.gradle.kts (lookup AGP ↔ Gradle compatibility matrix before changing). |

#### Current baseline (preserve unless a dependency / version bump forces a change)
- `compileSdk`, `minSdk`, `targetSdk` = via `flutter.compileSdkVersion` / `flutter.minSdkVersion` / `flutter.targetSdkVersion` (delegated to Flutter tooling).
- `ndkVersion = "27.0.12077973"` (pinned in app/build.gradle.kts).
- Java / Kotlin compile targets:
  - `compileOptions { sourceCompatibility = JavaVersion.VERSION_1_8 ; targetCompatibility = JavaVersion.VERSION_1_8 }`
  - `kotlinOptions { jvmTarget = JavaVersion.VERSION_1_8.toString() }`
- Dependencies:
  - `org.jetbrains.kotlin:kotlin-stdlib-jdk7:2.1.0`
  - `com.google.android.material:material:1.9.0`
- Gradle properties:
  - `org.gradle.jvmargs=-Xmx8G -XX:MaxMetaspaceSize=4G -XX:ReservedCodeCacheSize=512m -XX:+HeapDumpOnOutOfMemoryError`
  - `android.useAndroidX=true`
  - `android.enableJetifier=true`
  - `android.builtInKotlin=false`
  - `android.newDsl=false`
- If the heap is OOM-ing on a large build: the `-Xmx8G` line is in gradle.properties — bump to `-Xmx12G` / `-XX:MaxMetaspaceSize=6G` ONLY if a Gradle OOM actually appears; otherwise stick to baseline.

#### Fix process (version matrix)
1. Look up the **AGP ↔ Gradle ↔ Kotlin ↔ JDK compatibility matrix** for the versions you're targeting.
2. Change ONE thing at a time: e.g., bump AGP in settings.gradle.kts → bump Gradle wrapper URL for a matching Gradle version → re-run the build. Do not bump 3 variables in one edit.
3. Re-run `flutter.cmd build apk --debug` after every edit until you get a success.

---

### 2B. CocoaPods / iOS Errors (macOS Only)
- Edit `ios/Podfile` to fix `post_install` hooks (bump `config.build_settings['IPHONEOS_DEPLOYMENT_TARGET']` to a minimum required by google_mobile_ads / awesome_notifications if Pods report a too-low target; strip simulator architectures on M-series Macs with `arm64` EXCLUDED_ARCHS issues as needed).
- Clean + re-install:
  ```
  cd ios ; pod deintegrate ; pod install --repo-update
  flutter clean ; flutter pub get
  flutter build ios --no-codesign --debug
  ```

---

### 2C. Resource / Manifest Merger Errors
Symptoms:
- `Attribute application@name at AndroidManifest.xml:… requires a placeholder substitution but no value for <applicationId> is provided.`
- `Manifest merger failed : uses-sdk:minSdkVersion XX cannot be smaller than version YY declared in library [:awesome_notifications] / …/AndroidManifest.xml`
- Missing `<queries><package android:name="com.google.android.gms.ads" />` causing google_mobile_ads to fail boot.
- Missing `<meta-data android:name="com.google.android.gms.ads.APPLICATION_ID" …>` causing a crash on app startup.
- Missing `POST_NOTIFICATIONS` runtime permission or `BIND_NOTIFICATION_LISTENER_SERVICE` causing awesome_notifications `NotificationManager` null.

#### Fix workflow
Open `android/app/src/main/AndroidManifest.xml` (plus debug/profile variants as needed) and match each plugin's official setup guide:
- **`awesome_notifications`** → its manifest needs `<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>` (API 33+), plus a `<service>` entry for the notification listener service if its docs require one.
- **`google_mobile_ads`** → always add:
  - `<queries><package android:name="com.google.android.gms.ads"/></queries>` (Android 11+ package visibility).
  - `<meta-data android:name="com.google.android.gms.ads.APPLICATION_ID" android:value="ca-app-pub-3940256099942544~3347511713"/>` (or the real ID for this app) INSIDE the `<application>` block.
- For minSdk conflicts: bump `minSdk` ONLY in app-level build.gradle.kts (preferably via `flutter.minSdkVersion` override only if the plugin truly requires it — do not blindly raise minSdk without confirming the plugin's documented minimum). Document any minSdk bump and add it to architecture.json infrastructure.

After every manifest/build.gradle.kts edit: `flutter clean ; flutter pub get ; flutter.cmd build apk --debug`.

---

### 2D. Duplicate Classes / Classpath Conflicts
Symptoms:
- `java.lang.NoSuchMethodError: No static method ... in Lcom/google/common/...;` (Guava version mismatch).
- `Duplicate class kotlin.collections.jdk8.CollectionsJDK8Kt found in modules jetified-kotlin-stdlib-1.x (org.jetbrains.kotlin:kotlin-stdlib) and jetified-kotlin-stdlib-jdk8-1.x`
- `VerifyError` on app launch from a class compiled for a newer bytecode version than the app's runtime classpath.

#### Fix options (apply in `android/app/build.gradle.kts` `dependencies { ... }` block, then re-build)
1. **Gradle dependency constraints** — force a single version across all configurations:
   ```kotlin
   configurations.all {
       resolutionStrategy {
           force("org.jetbrains.kotlin:kotlin-stdlib:2.1.0")
           force("org.jetbrains.kotlin:kotlin-stdlib-jdk7:2.1.0")
       }
   }
   ```
2. **Per-dependency exclusions** — when ONE specific dependency pulls in a duplicate artifact:
   ```kotlin
   implementation("some.group:duplicate-source-artifact:X.Y.Z") {
       exclude(group = "org.jetbrains.kotlin", module = "kotlin-stdlib-jdk8")
   }
   ```
   Resolve the offending module via `./gradlew :app:dependencies` (on macOS/Linux) or the `Gradle: Show Dependencies` IDE view, then add EXACTLY one `exclude` to the guilty dependency declaration.

---

### 2E. R8 / Proguard Shrinker Failures
Symptom (release builds typically):
- `Compilation of classes with R8 failed` … `Caused by: java.lang.OutOfMemoryError: Java heap space` OR `WARNING: ... can't find referenced class ...`, followed by `Missing class … was not found (default R8 missing-class error)`.
- AOT-shrunk release build crashes at runtime with `ClassNotFoundException: com.umrhsn.car_note.SomeName$$ExternalSynthetic0`.

#### Fixes
- **Heap R8 / Gradle:** re-use / bump the `-Xmx8G -XX:MaxMetaspaceSize=4G` line in gradle.properties.
- **Add keep rules** to `android/app/proguard-rules.pro` with an INLINE comment explaining WHY each rule exists (so it can be removed later if the underlying issue is fixed). For example:
  ```proguard
  # awesome_notifications 0.10.1: reflection-based notification-action dispatch needs these service classes kept
  -keep class me.carda.awesome_notifications.** { *; }
  # google_mobile_ads 6.x: mediation adapters looked up by string class name
  -keep class com.google.android.gms.ads.** { *; }
  # Project domain models serialized via Hive; keep class names un-obfuscated so adapter lookup matches
  -keep class com.umrhsn.car_note.src.features.*.data.models.** { *; }
  ```
- After adding keep rules: re-build (start with release build if the crash was on release, as debug skips R8 by default).

---

## 3. Dependency Alignment — Native Plugin Versions vs Declared Build Versions

Two Flutter packages in this project carry NON-TRIVIAL Android/iOS setup steps and MUST stay aligned with the build toolchain declared above:
1. **`google_mobile_ads: ^6.0.0`** — requires the manifest APPLICATION_ID meta-data, AdManager package-visibility queries, and a minimum iOS 13.0 / reasonable minSdk for Android.
2. **`awesome_notifications: ^0.10.1`** — requires manifest permissions, possibly a notification service entry, and the Gradle/JDK target lines (Java 1.8 vs newer) line up with what awesome_notifications' build.gradle uses internally.

### Alignment workflow after ANY native build file change
1. Edit `android/build.gradle.kts` / app-level `build.gradle.kts` / `gradle.properties` / `settings.gradle.kts` / wrapper (§2A) or manifest (§2C) OR pubspec.yaml dep bump.
2. Run `flutter.cmd build apk --debug` end-to-end.
3. If success → good. Document any version bumps (e.g. AGP 8.4→8.5, Gradle 8.6→8.7) and add the updated versions to `architecture.json.meta.techStack` + run `python docs/architecture/build_html.py` per the Documentation Sync rule.
4. If failure → diagnose with §2A–§2E and re-iterate. Do NOT stop with "google_mobile_ads now requires AGP >=8.5 so we're broken" — either bump the build toolchain following §2A, or if you cannot bump, temporarily pin a lower google_mobile_ads version in pubspec.yaml that matches the current build setup, then tell the user what tradeoff you made. Do not leave the build broken.

---

## 4. "It Was Already Broken" Defense — Pure-Dart Work Exception

A defensive rule for when Step 0 fails, but you are 100% certain you did not cause the failure:

1. **`git stash`** (or equivalent) → revert your changes back to unmodified HEAD.
2. Run `flutter.cmd build apk --debug` on CLEAN HEAD.
3. **If the EXACT same failure reproduces on clean HEAD**, then:
   - For 100% pure-Dart tasks (e.g., refactoring a `string_helper.dart` extension, fixing a form_validation predicate, adding a utility function that nothing native touches) with **ZERO native surface-area change** — you MAY substitute Step 0 success with a successful `flutter.cmd test` run (test compilation implicitly verifies Dart compilation). Record the pre-existing failure for a tracking item.
   - **EXCEPTION DOES NOT APPLY** if your task touched ANY of: pubspec.yaml dependencies, a Flutter plugin with native setup (google_mobile_ads, awesome_notifications, hive, path_provider, file_saver, tutorial_coach_mark, flutter_screenutil, etc.), `AndroidManifest.xml`, any `.gradle*` / `.kts` Gradle file, `gradle.properties`, the NDK version pin, `Info.plist`, `Podfile`, or any native-language code (Kotlin/Java/Swift/ObjC). Even if clean HEAD also fails, fixing the broken native build becomes part of your task deliverable.
4. **If the failure does NOT reproduce on clean HEAD**, your code introduced it. You MUST fix it. No excuses.

---

## 5. Zero-Error Handoff — Final Verification Checklist

Before you consider a task "complete" for Step 0 purposes, all of these must be true:
- [ ] `flutter.cmd build apk --debug` terminal output includes a success line (`✓ Built build/app/outputs/flutter-apk/app-debug.apk` or equivalent) with exit code `0`.
- [ ] Zero ERROR / FATAL lines in the build output. Any surviving WARNINGs are demonstrated to have pre-existed on a clean HEAD build (screenshots / output diff attached or documented in task notes).
- [ ] If you edited native build files (build.gradle.kts pair, gradle.properties, settings.gradle.kts, wrapper, AndroidManifest.xml, Podfile, proguard-rules.pro), you re-ran the full build end-to-end after your final edit and got success.
- [ ] `google_mobile_ads: ^6.0.0` and `awesome_notifications: ^0.10.1` still have their required native setup intact (manifest meta-data, permissions, minSdk), verified by a successful build (and optional live launch via `flutter.cmd run --debug`).
- [ ] Any version bumps to AGP, Gradle, Kotlin, NDK, minSdk, targetSdk, or compileSdk are recorded in `architecture.json.meta.techStack` / `infrastructure`, followed by running `python docs/architecture/build_html.py` to regenerate the dashboard (per Documentation Sync rule triggers).

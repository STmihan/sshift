# CI and release builds

All builds run in `.github/workflows/release.yml`.

| Trigger           | What happens                                                            |
|-------------------|-------------------------------------------------------------------------|
| push to `master`  | analyze, test, build a signed APK, upload it as a workflow artifact     |
| tag `vX.Y.Z`      | same, plus a GitHub release marked latest                               |
| tag `vX.Y.Z-dev.N`| same, plus a GitHub pre-release (see `docs/features/updates.md`)        |

## Caching

GitHub Actions caches are scoped to the ref that created them. A cache created by a tag run is visible only to that tag, so tag-only builds never reused anything. A cache created on the default branch (`master`) is visible to every ref.

Because of that, the workflow also runs on every push to `master`: those runs write the caches, and tag runs read them.

- Flutter SDK and pub cache: `subosito/flutter-action` with `cache: true`.
- Gradle: `gradle/actions/setup-gradle` (Enhanced Caching, free for public repositories). It writes only on the default branch and is read-only on tags.
- `org.gradle.caching=true` in `android/gradle.properties` turns on the Gradle build cache, which `setup-gradle` saves together with the dependencies.

Runs on `master` cancel older in-progress runs on `master`; tag runs are never cancelled.

## Target ABI

The APK is built for `android-arm64` only. This drops 32-bit ARM and x86_64 devices and makes the build faster and the APK smaller, because Dart is AOT-compiled for a single ABI. It is still one APK per release, so the in-app updater keeps picking the single `.apk` asset.

## versionCode

`--build-number` is the workflow run number. Runs from `master` and from tags share the same counter, so the versionCode only grows and every release installs over the previous one.

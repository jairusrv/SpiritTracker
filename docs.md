# Internal Flutter Notes

## Structure

- `lib/main.dart`: UI, navigation, filters, local storage, language switching.
- `lib/catalog.dart`: generated spirit catalog. Keep sprite IDs stable.
- `assets/sprites/`: local `.webp` files. The app does not load remote images.
- `assets/app_icon.png`: app icon used inside the UI.

## Local State

Progress is saved with `shared_preferences`.

Keys:

- `found`: list of found spirit IDs.
- `mastery`: list of mastered spirit IDs.
- `language`: `es` or `en`.

Because progress is stored by ID, never rename or renumber an existing ID after release.

## Updating Sprites

1. Download each new sprite into `assets/sprites/spirit-XX.webp`.
2. Add a matching `SpiritData` entry in `lib/catalog.dart`.
3. Increase `version` in `pubspec.yaml`.
4. Increase the version shown in `lib/main.dart` inside `showAboutDialog`.
5. Run:

```powershell
flutter pub get
flutter analyze
flutter run
```

## Generating Platform Folders

If this folder only contains source files, generate Flutter platform folders with:

```powershell
flutter create .
```

This creates `android/`, `ios/`, `web/`, and other standard Flutter files while preserving `lib/`, `assets/`, and `pubspec.yaml`.

## Android Release Build

After Android platform files exist:

```powershell
flutter build appbundle --release
flutter build apk --release
```

The Play Store artifact is normally:

```text
build/app/outputs/bundle/release/app-release.aab
```

# Spirit Tracker Flutter

Flutter source version of Spirit Tracker.

## What Is Included

- 91 local sprite images in `assets/sprites/`
- Local progress storage with `shared_preferences`
- Found and mastery checks
- Filters by status and type
- Search
- Spanish and English UI
- About and Contact screens

## Run

Flutter is not installed on this machine's PATH at the time this source was generated.

After installing Flutter, run:

```powershell
cd work\flutter-spirit-tracker
flutter pub get
flutter run
```

If the Android/iOS platform folders are missing, generate them with:

```powershell
flutter create .
```

Then run again:

```powershell
flutter pub get
flutter run
```

## Manual Catalog Updates

The web/native app update guide is in:

```text
..\..\docs\manual-sprite-catalog-updates.md
```

For Flutter, copy each new local image to `assets/sprites/spirit-XX.webp`, add the new entry to `lib/catalog.dart`, and increase `version` in `pubspec.yaml`.

# SDCT Transcript GPA Calculator

Production-ready Flutter application for **transcript verification and GPA correctness checking** for SDCT / University of Swat grading policy.

## Important Disclaimer

This application is strictly for verification and preview purposes.

- It is **not** an official transcript issuing system.
- Every preview and generated PDF includes:
  - `UNOFFICIAL / FOR VERIFICATION ONLY - NOT AN OFFICIAL TRANSCRIPT`
  - A diagonal `UNOFFICIAL` watermark

## Platforms

- Android
- Windows (Desktop)

## Key Features

- Exact SDCT grading policy mapping (0–100 to GPA values)
- Exclusion rules for `I`, `W`, `P`, and `Ignore in GPA (NC)`
- Student transcript data entry
- Transcript-style preview screen
- A4 PDF generation with watermark and disclaimer
- Save, open, print, and share PDF (including WhatsApp via system share)
- Subject templates:
  - BS Computer Science
  - BS English
  - Custom templates
- Grading scale management:
  - Edit rows
  - Reset to defaults
  - Lock/unlock to prevent accidental changes
- Local history with search, regenerate, duplicate as template, delete
- Offline-first data persistence (Hive)

## Tech Stack

- Flutter (stable)
- Riverpod
- Hive
- `pdf` + `printing`
- `share_plus`
- `file_picker`
- `path_provider`
- `open_filex`
- `url_launcher`

## Project Structure

```text
lib/
  main.dart
  app.dart
  core/
    constants/
    utils/
    theme/
  features/
    grading_scale/
    transcript/
    pdf/
    history/
    about/
    templates/
  models/
  services/
  storage/
  widgets/
test/
```

## Quick Start

```bash
flutter pub get
flutter analyze
flutter test
```

Run on Windows:

```bash
flutter run -d windows
```

Run on Android (device/emulator required):

```bash
flutter run -d android
```

## Build Artifacts

### Android APK

```bash
flutter build apk --release
```

Output:

- `build/app/outputs/flutter-apk/app-release.apk`

### Windows Release

```bash
flutter build windows --release
```

Output:

- `build/windows/x64/runner/Release/sdct_transcript_gpa_calculator.exe`

Important: for Windows distribution, share the **entire Release folder** (or a zip of it), not only the `.exe`.

## Testing

Unit tests included for:

- GPA calculation correctness
- Exclusion rules correctness
- Rounding correctness (2 decimals)

Test file:

- `test/gpa_calculation_service_test.dart`

## Privacy & Data Handling

- Offline-first app
- No cloud backend
- No authentication
- No online storage of personal transcript data

## Developer

- Developed by: **Rashid Zada (Software Engineer)**
- WhatsApp: `03470983567`
- Email: `rashidzada6@gmail.com`


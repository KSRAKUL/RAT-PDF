<div align="center">

<img src="assets/images/logo_full.png" alt="RatPDF logo" width="150">

# RatPDF

**Rapid Asset Toolkit PDF: an offline PDF toolkit for Android**

Scan, convert, compress, edit, sign and organise documents without sending them to a server.

![Flutter 3.27](https://img.shields.io/badge/Flutter-3.27-02569B?logo=flutter&logoColor=white)
![Dart 3.6](https://img.shields.io/badge/Dart-3.6-0175C2?logo=dart&logoColor=white)
![Android 8.0+](https://img.shields.io/badge/Android-8.0%2B-3DDC84?logo=android&logoColor=white)
![License: MIT](https://img.shields.io/badge/License-MIT-C5161D)

</div>

## Overview

RatPDF puts everyday document work in one app. Every tool runs on the device, and the release build does not request internet permission, so documents stay on the phone unless you share them. Tools always write a new file and leave the original unchanged.

## Screenshots

| Home | Scan | Text recognition |
| :---: | :---: | :---: |
| ![Home screen](docs/images/screenshots/home.png) | ![Scanned pages](docs/images/screenshots/scan.png) | ![Text recognition](docs/images/screenshots/ocr.png) |

| Merge | Protect | Sign |
| :---: | :---: | :---: |
| ![Merging PDFs](docs/images/screenshots/merge.png) | ![Protecting a PDF](docs/images/screenshots/protect.png) | ![Drawing a signature](docs/images/screenshots/sign.png) |

## Features

| Tool | What it does |
| --- | --- |
| **Scan** | Photograph pages or import photos, mark the page corners, straighten the page, apply an Enhanced or Black & white filter, and save all pages as one PDF |
| **Convert** | Images, TXT and DOCX to PDF; PDF to PNG images, TXT and DOCX |
| **Compress** | Three levels for PDFs and images, with the real size before and after |
| **Merge** | Join PDFs in any order, keeping page sizes and selectable text |
| **Split** | Save chosen pages such as `1-3, 5`, or one PDF for every page |
| **Sign** | Draw a signature, then drag and resize it on any page of a PDF |
| **Protect** | Encrypt a PDF with a password (AES-256) |
| **Watermark** | Add diagonal text to every page |
| **OCR** | Read the text in a photo, correct it, copy it or save it as TXT |
| **PDF viewer** | Zoom, page counter, text search, and password-protected files |
| **Files** | Search, filter, share, print, rename, delete, or save a copy to the device |

### Appearance

The default is a clear light theme based on the logo colours. The Appearance menu on the home screen also offers dark and system themes and five accent colours: red, blue, green, violet and graphite. The choice is remembered.

## How it works

![RatPDF workflow](docs/images/workflow.svg)

1. **Add** a photo, image, text file, Word document or PDF.
2. **Process** it with one of the tools, on the device.
3. **Save**: the result is written to the RatPDF folder as a new file.
4. **Use** it: open, share, print, rename or export it from the Files screen.

## Getting started

**Requirements:** Flutter 3.27 or newer, JDK 17, Android SDK 35, and a device or emulator with Android 8.0 (API 26) or newer.

```bash
git clone https://github.com/KSRAKUL/RAT-PDF.git
cd RAT-PDF
flutter pub get
flutter run
```

Build a release APK for each processor type:

```bash
flutter build apk --release --split-per-abi
```

The release build is signed with the debug key. Add your own signing configuration in `android/app/build.gradle` before you distribute it.

## Architecture

![RatPDF architecture](docs/images/architecture.svg)

```text
lib/
  main.dart, app.dart     Entry point, themes
  core/
    constants/            Names, asset paths, colours
    errors/               AppException: messages that are safe to show
    services/             PDF editing, PDF creation, rendering, storage, permissions
    theme/                Light and dark themes built from the accent colour
    utils/                Names, sizes, page ranges, file picking
    widgets/              Shared layout: tool screen, file card, result card
  data/                   File record, SQLite database, repository
  providers/              Riverpod: file library and settings
  features/               One folder per tool
test/
  services/               PDF, DOCX, scan, storage
  widgets/                Home, tools, themes, file list
```

- Document services take bytes and return bytes, and run on background isolates, so the interface stays responsive and the services can be tested without a device.
- `FileLibrary` holds the only list of files. A change made in one screen shows in all others.
- Files and database records are always changed together by `FileRepository`.

### Main packages

| Package | Purpose |
| --- | --- |
| `flutter_riverpod` | State management |
| `syncfusion_flutter_pdf`, `syncfusion_flutter_pdfviewer` | Edit, encrypt, extract text from and view PDFs |
| `pdf`, `printing` | Create, render and print PDFs |
| `camera`, `image` | Capture and process scanned pages |
| `google_mlkit_text_recognition` | On-device OCR with a bundled model |
| `flutter_image_compress` | Image compression |
| `sqflite`, `shared_preferences` | File index and settings |

## Development

```bash
flutter analyze
flutter test
```

Set `RATPDF_TEST_OUTPUT` to an existing folder to keep the PDFs that the tests create.

## Permissions

| Permission | Why | Needed |
| --- | --- | --- |
| Camera | Photograph pages in the scanner | Only for camera scans |
| All files access (storage on Android 10 and older) | Keep documents in a `RatPDF` folder that other apps can open | Optional; without it files stay private inside the app |

## Current limits

- DOCX conversion handles text only. Pictures, tables and styling are not kept.
- Text to PDF supports Latin, Greek and Cyrillic scripts. OCR supports Latin script.
- Balanced and Strong compression turn PDF pages into images, so their text is no longer selectable. Light keeps it.
- A signature is a picture placed on the page, not a certificate-based digital signature.
- Password-protected PDFs can be viewed but not edited.
- Only Android is supported.

## Roadmap

- Automatic page edge detection
- Page reordering and rotation
- PDF form filling
- More scripts for text conversion and OCR

## Contributing

Issues and pull requests are welcome. Please run `flutter analyze` and `flutter test` before you open a pull request.

## License

RatPDF is released under the [MIT License](LICENSE). Third-party packages keep their own licenses. The Syncfusion packages are commercial software with a free community license for those who qualify; check the [Syncfusion terms](https://www.syncfusion.com/products/communitylicense) before you distribute the app. The bundled Roboto font uses the Apache License 2.0.

## Author

[KSRAKUL](https://github.com/KSRAKUL)

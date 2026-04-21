# RatPDF - Rapid Asset Toolkit PDF

<div align="center">

<img src="assets/images/logo.png" alt="RatPDF Logo" width="120"/>

**Fully Offline File Conversion, Compression, Scanning & Document Management**

[![Flutter](https://img.shields.io/badge/Flutter-3.6.0-02569B?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.6.0-0175C2?logo=dart)](https://dart.dev)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

</div>

---

## 📋 Overview

RatPDF is a comprehensive, privacy-focused Android application built with Flutter that provides powerful document management capabilities completely offline. No internet connection required, no data tracking, no cloud dependencies - your documents stay on your device.

### Key Features

- 🔄 **File Conversion** - Convert between PDF, images, text, and Word documents
- 🗜️ **PDF Compression** - Reduce file sizes while maintaining quality
- 📷 **Document Scanner** - Turn your camera into a powerful scanner
- 📝 **E-Signature** - Sign and annotate PDF documents
- 🔍 **OCR** - Extract text from images using optical character recognition
- 📁 **File Manager** - Organize and manage all your documents
- 🔒 **Privacy First** - Biometric authentication and fully offline operation
- 🎨 **Material Design 3** - Modern, clean UI with dark mode support

---

## 🎯 Core Features

### 1. Document Converter
Convert files between multiple formats:
- **Image to PDF** - JPEG, PNG, WebP → PDF
- **Text to PDF** - Plain text documents to formatted PDFs
- **Word to PDF** - DOCX documents (parsing support)
- **PDF Split/Merge** - Combine multiple PDFs or split them apart

### 2. PDF Compression
Intelligent compression algorithms to reduce PDF file sizes without significant quality loss.

### 3. Document Scanner
- Camera-based document scanning
- Auto edge detection (planned)
- Multi-page scanning
- Image enhancement and filters

### 4. OCR (Optical Character Recognition)
Extract text from images and scanned documents (Google ML Kit integration - planned).

### 5. E-Signature & Annotation
- Draw signatures
- Add text annotations
- Sign PDF documents
- Save signature templates

### 6. File Manager
- Browse all processed documents
- Search functionality
- Share files
- Delete and organize
- Recent files quick access

### 7. PDF Viewer
- View PDF documents
- Navigate pages
- Zoom and pan
- Password protection support (planned)

---

## 🏗️ Architecture

The project follows a clean architecture pattern with clear separation of concerns:

```
lib/
├── core/                    # Core utilities and services
│   ├── constants/          # App-wide constants (colors, strings, etc.)
│   ├── services/           # Core services (database, storage, permissions)
│   ├── theme/              # Material 3 theming
│   ├── utils/              # Utility functions
│   └── widgets/            # Reusable widgets
├── data/                   # Data layer
│   ├── datasources/        # Local data sources
│   ├── models/             # Data models
│   └── repositories/       # Repository implementations
├── domain/                 # Domain layer
│   ├── entities/           # Business entities
│   └── repositories/       # Repository interfaces
├── features/               # Feature modules
│   ├── converter/          # File conversion feature
│   ├── compressor/         # PDF compression feature
│   ├── scanner/            # Document scanner feature
│   ├── signature/          # E-signature feature
│   ├── ocr/                # OCR feature
│   ├── file_manager/       # File management feature
│   └── pdf_viewer/         # PDF viewer feature
├── presentation/           # Presentation layer
│   ├── providers/          # Riverpod state management
│   ├── screens/            # Main app screens
│   └── widgets/            # Screen-specific widgets
├── app.dart               # App root widget
└── main.dart              # App entry point
```

### Design Patterns Used

- **Clean Architecture** - Separation between data, domain, and presentation layers
- **Repository Pattern** - Abstract data sources from business logic
- **Provider Pattern** - State management using Riverpod
- **Service Locator** - Singleton services for database and storage

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK `^3.6.0`
- Dart SDK `^3.6.0`
- Android Studio / VS Code with Flutter extensions
- Android device or emulator (API 21+)

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/KSRAKUL/RAT-PDF.git
   cd RAT-PDF
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

4. **Build APK**
   ```bash
   flutter build apk --release
   ```

### Configuration

The app requires the following permissions (declared in `AndroidManifest.xml`):

- `READ_EXTERNAL_STORAGE` - Read files from device storage
- `WRITE_EXTERNAL_STORAGE` - Save processed files
- `MANAGE_EXTERNAL_STORAGE` - Manage document folders (Android 11+)
- `CAMERA` - Document scanning functionality
- `USE_BIOMETRIC` / `USE_FINGERPRINT` - Biometric authentication

---

## 📦 Dependencies

### Core Dependencies

| Package | Version | Purpose |
|---------|---------|---------|
| `flutter_riverpod` | ^2.6.1 | State management |
| `file_picker` | ^8.1.3 | File selection |
| `path_provider` | ^2.1.5 | Access device directories |
| `sqflite` | ^2.4.1 | Local database |

### PDF & Document Processing

| Package | Version | Purpose |
|---------|---------|---------|
| `pdf` | ^3.11.1 | PDF generation |
| `printing` | ^5.13.3 | PDF printing/sharing |
| `archive` | ^4.0.2 | Archive handling |
| `xml` | ^6.5.0 | XML parsing (for DOCX) |

### Image Processing

| Package | Version | Purpose |
|---------|---------|---------|
| `flutter_image_compress` | ^2.3.0 | Image compression |
| `image` | ^4.3.0 | Image manipulation |

### Planned Features

The following dependencies are commented out and ready for future implementation:

- `camera` - Camera integration for document scanning
- `google_mlkit_text_recognition` - OCR functionality
- `ffmpeg_kit_flutter_min` - Video/media processing

### Utilities

| Package | Version | Purpose |
|---------|---------|---------|
| `permission_handler` | ^11.3.1 | Runtime permissions |
| `share_plus` | ^10.1.3 | File sharing |
| `local_auth` | ^2.3.0 | Biometric authentication |
| `open_file` | ^3.5.7 | Open files with system apps |
| `uuid` | ^4.5.1 | Unique ID generation |
| `intl` | ^0.19.0 | Internationalization |

---

## 🗄️ Database Schema

The app uses SQLite (`sqflite`) for local data storage with the following schema:

### Files Table
```sql
CREATE TABLE files (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  path TEXT NOT NULL,
  type TEXT NOT NULL,
  size INTEGER NOT NULL,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
)
```

**Fields:**
- `id` - UUID v4 identifier
- `name` - Display name of the file
- `path` - Absolute file path on device
- `type` - File type/category (pdf, image, doc, etc.)
- `size` - File size in bytes
- `created_at` - ISO 8601 timestamp
- `updated_at` - ISO 8601 timestamp

---

## 🎨 UI/UX Design

### Theme System

The app implements Material Design 3 with comprehensive theming:

- **Light Theme** - Clean, bright interface for daytime use
- **Dark Theme** - OLED-friendly dark mode for low-light environments
- **Dynamic Theme Toggle** - Instant theme switching
- **Custom Color System** - Consistent color palette across all screens

### Color Palette

**Primary Colors:**
- Primary: `#2E75B6` (Blue)
- Success: `#4CAF50` (Green)
- Warning: `#FF9800` (Orange)
- Error: `#F44336` (Red)

**Icon Colors (8 variants):**
- Blue, Pink, Green, Orange, Purple, Teal, Rose, Amber

### Typography
- Default Font: **Inter** (via Google Fonts)
- Fallback: System font
- Size Range: 11sp - 32sp
- Weights: Regular (400), Medium (500), SemiBold (600), Bold (700)

### Animations
- Page transitions: 300ms with cubic easing
- Quick animations: 200ms
- Loading overlays with smooth fade-in/out
- Bottom sheet expansion/collapse

---

## 📱 Screens & Navigation

### Main Screens

1. **Splash Screen** (`splash_screen.dart`)
   - App initialization
   - Database setup
   - Permission checks

2. **Home Screen** (`home_screen.dart`)
   - Quick action grid (8 main tools)
   - Recent files list
   - Theme toggle
   - Search access

3. **Converter Screen** (`converter_screen.dart`)
   - Format selection
   - File picker
   - Conversion progress
   - Output preview

4. **Compressor Screen** (`compressor_screen.dart`)
   - PDF compression
   - Quality settings
   - Size comparison

5. **Scanner Screen** (`scanner_screen.dart`)
   - Camera preview
   - Auto/manual capture
   - Multi-page scanning

6. **Signature Screen** (`signature_screen.dart`)
   - Drawing canvas
   - Signature templates
   - PDF annotation

7. **OCR Screen** (`ocr_screen.dart`)
   - Image selection
   - Text extraction
   - Result export

8. **File Manager Screen** (`file_manager_screen.dart`)
   - File browsing
   - Search/filter
   - Batch operations

9. **PDF Viewer Screen** (`pdf_viewer_screen.dart`)
   - Document rendering
   - Page navigation
   - Zoom controls

### Navigation Pattern

- **Slide Transitions** - Right-to-left screen transitions
- **Modal Bottom Sheets** - For tool selection
- **Page Routes** - Stack-based navigation
- **Safe Area** - Proper handling of notches and system UI

---

## 🔐 Security & Privacy

### Privacy-First Design

- ✅ **100% Offline** - No network requests, no telemetry
- ✅ **Local Processing** - All operations on-device
- ✅ **No Analytics** - Zero tracking or user profiling
- ✅ **No Cloud Storage** - Documents never leave your device
- ✅ **Biometric Protection** - Optional fingerprint/face unlock
- ✅ **Open Source** - Transparent, auditable code

### Permissions Justification

| Permission | Usage | Required |
|------------|-------|----------|
| Storage (Read/Write) | Access and save files | ✅ Yes |
| Camera | Document scanning | Optional |
| Biometric | App security | Optional |

---

## 🛠️ Development

### Project Structure

The codebase follows Flutter best practices with clear separation:

- **Feature-First** - Each feature is self-contained
- **Clean Architecture** - Domain, data, and presentation layers
- **Dependency Injection** - Services accessed via singletons
- **State Management** - Riverpod for reactive state

### Code Style

- Dart style guide compliant
- Analysis options configured (`analysis_options.yaml`)
- Linting rules enforced
- Format on save recommended

### Testing

Test structure:
```
test/
└── widget_test.dart    # Widget tests
```

Run tests:
```bash
flutter test
```

### Build Variants

The app can be built in multiple configurations:

```bash
# Debug build (for development)
flutter run

# Profile build (for performance testing)
flutter run --profile

# Release build (for production)
flutter build apk --release
flutter build appbundle --release
```

---

## 📊 Performance Considerations

### Optimization Strategies

1. **Image Compression** - Automatic compression for large images
2. **Lazy Loading** - File lists load incrementally
3. **Database Indexing** - Optimized queries on file metadata
4. **Memory Management** - Dispose resources properly
5. **Build Optimization** - R8/ProGuard for release builds

### Target Performance

- App startup: < 2 seconds
- File conversion: Depends on size (avg 1-5 seconds)
- UI responsiveness: 60 FPS maintained
- Memory footprint: < 150MB typical usage

---

## 🐛 Known Issues & Limitations

### Current Limitations

- OCR requires Google ML Kit setup (currently commented out)
- Camera scanning implementation pending
- Video processing not yet implemented
- iOS version not available (Android-only currently)

### Future Enhancements

- [ ] Implement camera-based document scanning
- [ ] Add OCR text recognition
- [ ] Support for video file processing (FFmpeg)
- [ ] Cloud backup option (optional, encrypted)
- [ ] Batch file operations
- [ ] PDF form filling
- [ ] Watermark addition
- [ ] Page reordering in PDF viewer
- [ ] iOS support

---

## 🤝 Contributing

Contributions are welcome! Please follow these guidelines:

1. **Fork the repository**
2. **Create a feature branch**
   ```bash
   git checkout -b feature/amazing-feature
   ```
3. **Commit your changes**
   ```bash
   git commit -m 'Add amazing feature'
   ```
4. **Push to the branch**
   ```bash
   git push origin feature/amazing-feature
   ```
5. **Open a Pull Request**

### Code Contribution Guidelines

- Follow Dart style guide
- Add tests for new features
- Update documentation
- Ensure all tests pass
- Keep commits atomic and well-described

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 👨‍💻 Author

**KSRAKUL**

- GitHub: [@KSRAKUL](https://github.com/KSRAKUL)
- Project: [RAT-PDF](https://github.com/KSRAKUL/RAT-PDF)

---

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- Material Design team for design guidelines
- Open source community for packages and libraries
- All contributors who help improve this project

---

## 📞 Support

If you encounter any issues or have questions:

1. **Check existing issues** - [GitHub Issues](https://github.com/KSRAKUL/RAT-PDF/issues)
2. **Create a new issue** - Provide detailed information
3. **Discussions** - Join the community discussions

---

## 🗺️ Roadmap

### Version 1.0 (Current)
- ✅ Core file conversion
- ✅ PDF compression
- ✅ File management
- ✅ E-signature support
- ✅ Dark/light themes

### Version 1.1 (Planned)
- 📷 Document scanner with camera
- 🔍 OCR text extraction
- 📝 PDF form filling
- 🎨 More annotation tools

### Version 2.0 (Future)
- 🎥 Video processing
- ☁️ Optional cloud sync (encrypted)
- 📱 iOS support
- 🌐 Multi-language support

---

<div align="center">

**Made with ❤️ using Flutter**

⭐ Star this repo if you find it useful!

</div>

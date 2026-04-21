/// App-wide constants for RatPDF
class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'RatPDF';
  static const String appVersion = '1.0.0';
  static const String appTagline = 'Rapid Asset Toolkit PDF';

  // Storage directories
  static const String rootDirName = 'RatPDF';
  static const String pdfsDirName = 'PDFs';
  static const String imagesDirName = 'Images';
  static const String audioDirName = 'Audio';
  static const String videosDirName = 'Videos';
  static const String scansDirName = 'Scans';
  static const String compressedDirName = 'Compressed';
  static const String documentsDirName = 'Documents';

  // Database
  static const String databaseName = 'ratpdf.db';
  static const int databaseVersion = 1;
  static const String filesTable = 'files';

  // Performance
  static const int maxBatchSize = 20;
  static const int compressionQualityLow = 30;
  static const int compressionQualityMedium = 60;
  static const int compressionQualityHigh = 85;

  // File types
  static const List<String> supportedImageFormats = ['jpg', 'jpeg', 'png', 'webp', 'bmp', 'gif'];
  static const List<String> supportedVideoFormats = ['mp4', 'avi', 'mkv', 'mov', 'wmv', 'flv'];
  static const List<String> supportedAudioFormats = ['mp3', 'wav', 'aac', 'ogg', 'flac', 'm4a'];
}

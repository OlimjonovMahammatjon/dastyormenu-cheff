abstract class AppConstants {
  static const String appName = 'Dastyor Kitchen';
  static const String correctPin = '1234';

  /// Orders older than this many minutes are flagged as delayed
  static const int delayThresholdMinutes = 20;

  /// Minimum touch target size (logical pixels)
  static const double minTouchTarget = 60.0;
}

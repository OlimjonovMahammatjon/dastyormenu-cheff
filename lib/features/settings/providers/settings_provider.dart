import 'package:flutter_riverpod/flutter_riverpod.dart';

class AppSettings {
  final bool soundEnabled;
  final bool notificationsEnabled;
  final int delayThreshold;
  final String language;
  final bool autoRefresh;

  const AppSettings({
    this.soundEnabled = true,
    this.notificationsEnabled = true,
    this.delayThreshold = 20,
    this.language = 'Uzbek',
    this.autoRefresh = true,
  });

  AppSettings copyWith({
    bool? soundEnabled,
    bool? notificationsEnabled,
    int? delayThreshold,
    String? language,
    bool? autoRefresh,
  }) {
    return AppSettings(
      soundEnabled: soundEnabled ?? this.soundEnabled,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      delayThreshold: delayThreshold ?? this.delayThreshold,
      language: language ?? this.language,
      autoRefresh: autoRefresh ?? this.autoRefresh,
    );
  }
}

class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier() : super(const AppSettings());

  void setSound(bool v) => state = state.copyWith(soundEnabled: v);
  void setNotifications(bool v) =>
      state = state.copyWith(notificationsEnabled: v);
  void setDelayThreshold(int v) => state = state.copyWith(delayThreshold: v);
  void setLanguage(String v) => state = state.copyWith(language: v);
  void setAutoRefresh(bool v) => state = state.copyWith(autoRefresh: v);
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  return SettingsNotifier();
});

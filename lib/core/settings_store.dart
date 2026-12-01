import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings {
  const AppSettings({
    this.soundEnabled = true,
    this.hapticsEnabled = true,
  });

  final bool soundEnabled;
  final bool hapticsEnabled;

  AppSettings copyWith({
    bool? soundEnabled,
    bool? hapticsEnabled,
  }) {
    return AppSettings(
      soundEnabled: soundEnabled ?? this.soundEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
    );
  }
}

class SettingsStore {
  static const soundKey = 'notification_sound_enabled';
  static const hapticsKey = 'notification_haptics_enabled';

  Future<AppSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    return AppSettings(
      soundEnabled: prefs.getBool(soundKey) ?? true,
      hapticsEnabled: prefs.getBool(hapticsKey) ?? true,
    );
  }

  Future<void> setSoundEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(soundKey, value);
  }

  Future<void> setHapticsEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(hapticsKey, value);
  }
}

class OnboardingStore {
  static const completedKey = 'onboarding_completed_v1';

  Future<bool> isCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(completedKey) ?? false;
  }

  Future<void> markCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(completedKey, true);
  }
}

class SettingsController extends ChangeNotifier {
  SettingsController(this._store);

  final SettingsStore _store;
  AppSettings _settings = const AppSettings();

  bool get soundEnabled => _settings.soundEnabled;
  bool get hapticsEnabled => _settings.hapticsEnabled;

  Future<void> load() async {
    _settings = await _store.load();
    notifyListeners();
  }

  Future<void> setSoundEnabled(bool value) async {
    if (_settings.soundEnabled == value) return;
    _settings = _settings.copyWith(soundEnabled: value);
    notifyListeners();
    await _store.setSoundEnabled(value);
  }

  Future<void> setHapticsEnabled(bool value) async {
    if (_settings.hapticsEnabled == value) return;
    _settings = _settings.copyWith(hapticsEnabled: value);
    notifyListeners();
    await _store.setHapticsEnabled(value);
  }
}

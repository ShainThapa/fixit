import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/enums.dart';
import 'core_providers.dart';

/// Device-level preferences, saved in SharedPreferences so they apply before
/// sign-in (e.g. the onboarding slides already show in Nepali).
@immutable
class AppSettings {
  const AppSettings({
    this.language = AppLanguage.en,
    this.themeMode = ThemeMode.system,
    this.onboardingSeen = false,
    this.pendingRole,
    this.textScale = 1.0,
  });

  final AppLanguage language;
  final ThemeMode themeMode;
  final bool onboardingSeen;

  /// Role picked on the welcome screen, used until the profile exists.
  final UserRole? pendingRole;

  /// Extra in-app text size on top of the system setting (1.0 = normal).
  final double textScale;

  Locale get locale => Locale(language.name);

  AppSettings copyWith({
    AppLanguage? language,
    ThemeMode? themeMode,
    bool? onboardingSeen,
    UserRole? pendingRole,
    double? textScale,
  }) => AppSettings(
    language: language ?? this.language,
    themeMode: themeMode ?? this.themeMode,
    onboardingSeen: onboardingSeen ?? this.onboardingSeen,
    pendingRole: pendingRole ?? this.pendingRole,
    textScale: textScale ?? this.textScale,
  );
}

class SettingsController extends Notifier<AppSettings> {
  static const _kLanguage = 'settings.language';
  static const _kTheme = 'settings.themeMode';
  static const _kOnboarding = 'settings.onboardingSeen';
  static const _kRole = 'settings.pendingRole';
  static const _kTextScale = 'settings.textScale';

  @override
  AppSettings build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final roleName = prefs.getString(_kRole);
    return AppSettings(
      language: AppLanguage.fromCode(prefs.getString(_kLanguage)),
      themeMode: ThemeMode.values.asNameMap()[prefs.getString(_kTheme)] ?? ThemeMode.system,
      onboardingSeen: prefs.getBool(_kOnboarding) ?? false,
      pendingRole: UserRole.values.asNameMap()[roleName],
      textScale: prefs.getDouble(_kTextScale) ?? 1.0,
    );
  }

  void setLanguage(AppLanguage language) {
    ref.read(sharedPreferencesProvider).setString(_kLanguage, language.name);
    state = state.copyWith(language: language);
  }

  void setThemeMode(ThemeMode mode) {
    ref.read(sharedPreferencesProvider).setString(_kTheme, mode.name);
    state = state.copyWith(themeMode: mode);
  }

  void completeOnboarding() {
    ref.read(sharedPreferencesProvider).setBool(_kOnboarding, true);
    state = state.copyWith(onboardingSeen: true);
  }

  void setTextScale(double scale) {
    ref.read(sharedPreferencesProvider).setDouble(_kTextScale, scale);
    state = state.copyWith(textScale: scale);
  }

  void setPendingRole(UserRole role) {
    ref.read(sharedPreferencesProvider).setString(_kRole, role.name);
    state = state.copyWith(pendingRole: role);
  }
}

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(SettingsController.new);

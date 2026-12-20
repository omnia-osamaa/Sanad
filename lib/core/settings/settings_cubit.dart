import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings extends Equatable {
  const AppSettings({
    this.textScale = 1.0,
    this.highContrast = false,
    this.speakOnLongPress = true,
    this.languageCode = 'ar',
  });

  /// Multiplier applied on top of system text scaling (1.0, 1.18, 1.35).
  final double textScale;
  final bool highContrast;
  final bool speakOnLongPress;

  /// `'ar'` (Arabic, RTL) or `'en'` (English, LTR).
  final String languageCode;

  bool get isArabic => languageCode == 'ar';

  AppSettings copyWith({
    double? textScale,
    bool? highContrast,
    bool? speakOnLongPress,
    String? languageCode,
  }) {
    return AppSettings(
      textScale: textScale ?? this.textScale,
      highContrast: highContrast ?? this.highContrast,
      speakOnLongPress: speakOnLongPress ?? this.speakOnLongPress,
      languageCode: languageCode ?? this.languageCode,
    );
  }

  @override
  List<Object?> get props => [textScale, highContrast, speakOnLongPress, languageCode];
}

class SettingsCubit extends Cubit<AppSettings> {
  SettingsCubit(this._prefs) : super(_load(_prefs));

  final SharedPreferences _prefs;

  static const String _scaleKey = 'settings_text_scale';
  static const String _contrastKey = 'settings_high_contrast';
  static const String _speakKey = 'settings_speak_on_long_press';
  static const String _langKey = 'settings_lang';

  static AppSettings _load(SharedPreferences prefs) {
    return AppSettings(
      textScale: prefs.getDouble(_scaleKey) ?? 1.0,
      highContrast: prefs.getBool(_contrastKey) ?? false,
      speakOnLongPress: prefs.getBool(_speakKey) ?? true,
      languageCode: prefs.getString(_langKey) ?? 'ar',
    );
  }

  Future<void> setTextScale(double value) async {
    final clamped = value.clamp(0.9, 1.5).toDouble();
    emit(state.copyWith(textScale: clamped));
    await _prefs.setDouble(_scaleKey, clamped);
  }

  Future<void> setHighContrast(bool enabled) async {
    emit(state.copyWith(highContrast: enabled));
    await _prefs.setBool(_contrastKey, enabled);
  }

  Future<void> setSpeakOnLongPress(bool enabled) async {
    emit(state.copyWith(speakOnLongPress: enabled));
    await _prefs.setBool(_speakKey, enabled);
  }

  Future<void> setLanguage(String code) async {
    final normalized = code == 'ar' ? 'ar' : 'en';
    emit(state.copyWith(languageCode: normalized));
    await _prefs.setString(_langKey, normalized);
  }
}

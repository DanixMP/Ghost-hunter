import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../detector/calibration.dart';
import '../models/app_settings.dart';
import '../models/field_trial.dart';
import '../models/signal_audit.dart';

class AppPreferences {
  AppPreferences({SharedPreferencesAsync? preferences})
    : _preferences = preferences,
      _memory = null;

  AppPreferences.memory() : _preferences = null, _memory = <String, String>{};

  static const _settingsKey = 'detector_settings_v1';
  static const _calibrationKey = 'calibration_profile_v1';
  static const _fieldTrialsKey = 'field_trials_v1';
  static const _signalAuditKey = 'signal_audit_v1';

  SharedPreferencesAsync? _preferences;
  final Map<String, String>? _memory;

  SharedPreferencesAsync get _store =>
      _preferences ??= SharedPreferencesAsync();

  Future<AppSettings> loadSettings() async {
    final json = await _readJson(_settingsKey);
    if (json == null) {
      return const AppSettings();
    }
    try {
      return AppSettings.fromJson(json);
    } on Object {
      return const AppSettings();
    }
  }

  Future<void> saveSettings(AppSettings settings) {
    return _writeJson(_settingsKey, settings.toJson());
  }

  Future<CalibrationProfile?> loadCalibration() async {
    final json = await _readJson(_calibrationKey);
    if (json == null) {
      return null;
    }
    try {
      return CalibrationProfile(
        baselineVariance: (json['baselineVariance']! as num).toDouble(),
        calibratedAt: DateTime.parse(json['calibratedAt']! as String),
        sampleCount: (json['sampleCount']! as num).toInt(),
      );
    } on Object {
      return null;
    }
  }

  Future<void> saveCalibration(CalibrationProfile profile) {
    return _writeJson(_calibrationKey, {
      'baselineVariance': profile.baselineVariance,
      'calibratedAt': profile.calibratedAt.toIso8601String(),
      'sampleCount': profile.sampleCount,
    });
  }

  Future<FieldTrialResults> loadFieldTrials() async {
    final json = await _readJson(_fieldTrialsKey);
    if (json == null) {
      return FieldTrialResults();
    }
    try {
      return FieldTrialResults.fromJson(json);
    } on Object {
      return FieldTrialResults();
    }
  }

  Future<void> saveFieldTrials(FieldTrialResults results) {
    return _writeJson(_fieldTrialsKey, results.toJson());
  }

  Future<SignalAuditSummary?> loadSignalAudit() async {
    final json = await _readJson(_signalAuditKey);
    if (json == null) {
      return null;
    }
    try {
      return SignalAuditSummary.fromJson(json);
    } on Object {
      return null;
    }
  }

  Future<void> saveSignalAudit(SignalAuditSummary summary) {
    return _writeJson(_signalAuditKey, summary.toJson());
  }

  Future<Map<String, Object?>?> _readJson(String key) async {
    final memory = _memory;
    final encoded = memory != null ? memory[key] : await _store.getString(key);
    if (encoded == null) {
      return null;
    }
    try {
      final decoded = jsonDecode(encoded);
      return decoded is Map<String, Object?> ? decoded : null;
    } on Object {
      return null;
    }
  }

  Future<void> _writeJson(String key, Map<String, Object> value) {
    final encoded = jsonEncode(value);
    final memory = _memory;
    if (memory != null) {
      memory[key] = encoded;
      return Future.value();
    }
    return _store.setString(key, encoded);
  }
}

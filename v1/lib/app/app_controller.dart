import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';

import '../detector/calibration.dart';
import '../detector/detector.dart';
import '../logging/csv_logger.dart';
import '../models/app_settings.dart';
import '../models/field_trial.dart';
import '../models/signal_audit.dart';
import '../persistence/app_preferences.dart';
import '../signal/signal_rate_tracker.dart';
import '../signal/signal_sample.dart';
import '../signal/signal_source.dart';

class AppController extends ChangeNotifier {
  AppController({
    required SignalSource signalSource,
    AppPreferences? preferences,
    CsvLogger? logger,
    this.calibrationDuration = const Duration(seconds: 20),
    this.auditDuration = const Duration(minutes: 2),
    this.requestPermission = true,
  }) : _signalSource = signalSource,
       _preferences = preferences ?? AppPreferences(),
       _logger = logger ?? CsvLogger(),
       _detector = Detector(const DetectorConfig());

  final SignalSource _signalSource;
  final AppPreferences _preferences;
  final CsvLogger _logger;
  final Detector _detector;
  final SignalRateTracker _rateTracker = SignalRateTracker();
  final Duration calibrationDuration;
  final Duration auditDuration;
  final bool requestPermission;

  StreamSubscription<SignalSample>? _subscription;
  Timer? _calibrationTimer;
  Timer? _auditTimer;
  Timer? _freshnessTimer;
  DateTime? _calibrationStartedAt;
  DateTime? _calibrationEndsAt;
  DateTime? _auditStartedAt;
  DateTime? _auditEndsAt;
  int? _auditLastRssi;
  int _auditSamples = 0;
  int _auditChangedReadings = 0;
  DateTime? _previousSampleAt;
  Duration? _sampleInterval;
  final List<int> _calibrationSamples = [];
  bool _disposed = false;
  bool _paused = false;

  bool isInitialized = false;
  bool isBusy = false;
  bool isLogOperationBusy = false;
  String? errorMessage;
  String permissionLabel = 'Not checked';
  AppSettings settings = const AppSettings();
  CalibrationProfile? calibration;
  FieldTrialResults fieldTrials = FieldTrialResults();
  SignalAuditSummary? latestAudit;
  DetectorResult? latestResult;
  final List<DetectorResult> history = [];
  final ValueNotifier<GhostHunterVisualTheme> _visualThemeNotifier =
      ValueNotifier(GhostHunterVisualTheme.educational);

  ValueListenable<GhostHunterVisualTheme> get visualThemeListenable =>
      _visualThemeNotifier;

  bool get isMonitoring => _signalSource.isRunning;
  bool get isLogging => _logger.isLogging;
  bool get isCalibrating => _calibrationEndsAt != null;
  bool get isAuditing => _auditEndsAt != null;
  double get samplesPerSecond => _rateTracker.samplesPerSecond;
  Duration? get sampleInterval => _sampleInterval;

  Duration? get sampleAge {
    final sample = latestResult?.sample;
    return sample == null ? null : DateTime.now().difference(sample.timestamp);
  }

  bool get isSignalStale {
    final age = sampleAge;
    if (age == null) {
      return true;
    }
    return age.inMilliseconds > _staleLimitMilliseconds;
  }

  int get _staleLimitMilliseconds {
    final measuredLimit = (_sampleInterval?.inMilliseconds ?? 0) * 3;
    return measuredLimit > 2000 ? measuredLimit : 2000;
  }

  Duration? get estimatedWindowSpan {
    final rate = samplesPerSecond;
    if (rate <= 0) {
      return null;
    }
    return Duration(milliseconds: (settings.windowSize / rate * 1000).round());
  }

  Duration get calibrationRemaining => _remaining(_calibrationEndsAt);
  Duration get auditRemaining => _remaining(_auditEndsAt);

  double get calibrationProgress {
    if (!isCalibrating) {
      return 0;
    }
    return 1 -
        (calibrationRemaining.inMilliseconds /
                calibrationDuration.inMilliseconds)
            .clamp(0, 1);
  }

  double get auditProgress {
    if (!isAuditing) {
      return 0;
    }
    return 1 -
        (auditRemaining.inMilliseconds / auditDuration.inMilliseconds).clamp(
          0,
          1,
        );
  }

  double get threshold =>
      calibration?.thresholdFor(settings.thresholdMultiplier) ??
      settings.thresholdMultiplier;

  double get sensitivity =>
      ((8 - settings.thresholdMultiplier) / 6 * 100).clamp(0, 100);

  Future<void> initialize() async {
    if (isInitialized || isBusy) {
      return;
    }
    isBusy = true;
    _notify();
    try {
      try {
        settings = await _preferences.loadSettings();
        if (_disposed) return;
        calibration = await _preferences.loadCalibration();
        if (_disposed) return;
        fieldTrials = await _preferences.loadFieldTrials();
        if (_disposed) return;
        latestAudit = await _preferences.loadSignalAudit();
        if (_disposed) return;
        _visualThemeNotifier.value = settings.visualTheme;
      } catch (error) {
        errorMessage = 'Saved experiment data could not be loaded: $error';
      }
      try {
        await _logger.initialize();
      } catch (error) {
        errorMessage = 'Saved CSV logs could not be inspected: $error';
      }
      if (_disposed) return;
      _syncDetectorConfig();

      if (kIsWeb) {
        permissionLabel = 'Not required on web';
      } else if (requestPermission) {
        final status = await Permission.locationWhenInUse.request();
        if (_disposed) return;
        permissionLabel = _permissionDescription(status);
      } else {
        permissionLabel = 'Skipped for test source';
      }

      _subscription = _signalSource.samples.listen(
        _onSample,
        onError: (Object error, StackTrace stackTrace) {
          _interruptTimedRuns();
          errorMessage = _friendlySignalError(error);
          _notify();
        },
      );
      if (!_paused) {
        await _signalSource.start();
      }
      if (_disposed) return;
      _startFreshnessTimer();
      isInitialized = true;
    } catch (error) {
      if (!_disposed) {
        errorMessage = _friendlySignalError(error);
      }
    } finally {
      isBusy = false;
      _notify();
    }
  }

  Future<void> retrySignal() async {
    if (_disposed || _paused) {
      return;
    }
    errorMessage = null;
    try {
      if (!_signalSource.isRunning) {
        await _signalSource.start();
      }
    } catch (error) {
      errorMessage = _friendlySignalError(error);
    }
    _notify();
  }

  Future<void> openPermissions() => openAppSettings();

  Future<void> pause() async {
    if (_disposed || _paused) {
      return;
    }
    _paused = true;
    _freshnessTimer?.cancel();
    _freshnessTimer = null;
    final interrupted = isCalibrating || isAuditing || isLogging;
    _interruptTimedRuns();
    await _signalSource.stop();
    if (_logger.isLogging) {
      await _logger.stop();
    }
    _detector.reset();
    _rateTracker.reset();
    _previousSampleAt = null;
    _sampleInterval = null;
    latestResult = null;
    if (interrupted) {
      errorMessage =
          'The active capture was stopped when Ghost Hunter left the foreground. Start it again for a continuous trial.';
    }
    _notify();
  }

  Future<void> resume() async {
    if (_disposed || !_paused) {
      return;
    }
    _paused = false;
    if (!isInitialized) {
      return;
    }
    _detector.reset();
    _rateTracker.reset();
    try {
      await _signalSource.start();
      _startFreshnessTimer();
    } catch (error) {
      errorMessage = _friendlySignalError(error);
    }
    _notify();
  }

  void _onSample(SignalSample sample) {
    if (_disposed || _paused) {
      return;
    }
    errorMessage = null;
    final previousSampleAt = _previousSampleAt;
    if (previousSampleAt != null &&
        sample.timestamp.isAfter(previousSampleAt)) {
      final interval = sample.timestamp.difference(previousSampleAt);
      if (interval.inMilliseconds > _staleLimitMilliseconds) {
        _detector.reset();
        _rateTracker.reset();
      } else {
        _sampleInterval = _sampleInterval == null
            ? interval
            : Duration(
                milliseconds:
                    ((_sampleInterval!.inMilliseconds * 0.75) +
                            (interval.inMilliseconds * 0.25))
                        .round(),
              );
      }
    }
    _previousSampleAt = sample.timestamp;
    _rateTracker.add(sample.timestamp);
    final result = _detector.addSample(sample);
    latestResult = result;
    history.add(result);
    if (history.length > 120) {
      history.removeRange(0, history.length - 120);
    }
    _logger.write(result);

    if (isCalibrating) {
      _calibrationSamples.add(sample.rssi);
    }
    if (isAuditing) {
      _auditSamples += 1;
      if (_auditLastRssi != null && _auditLastRssi != sample.rssi) {
        _auditChangedReadings += 1;
      }
      _auditLastRssi = sample.rssi;
    }
    if (result.stateChanged &&
        result.state == PresenceState.present &&
        settings.alertsEnabled) {
      unawaited(_sendPresenceAlert());
    }
    _notify();
  }

  Future<void> toggleLogging() async {
    if (isLogOperationBusy || _disposed) {
      return;
    }
    isLogOperationBusy = true;
    _notify();
    try {
      if (_logger.isLogging) {
        await _logger.stop();
      } else {
        await _logger.start(
          LogSessionMetadata(
            windowSize: settings.windowSize,
            holdSeconds: settings.holdSeconds,
            thresholdMultiplier: settings.thresholdMultiplier,
            baselineVariance: calibration?.baselineVariance,
            calibratedAt: calibration?.calibratedAt,
          ),
        );
      }
      errorMessage = null;
    } catch (error) {
      errorMessage = 'The CSV log could not be updated: $error';
    } finally {
      isLogOperationBusy = false;
    }
    _notify();
  }

  Future<String?> exportLatestLog() async {
    if (isLogOperationBusy) {
      return 'Wait for the current log operation to finish.';
    }
    if (_logger.isLogging) {
      return 'Stop logging before exporting so the CSV is complete.';
    }
    isLogOperationBusy = true;
    _notify();
    try {
      final file = _logger.latestFile;
      if (file == null || !await file.exists()) {
        return 'Start logging before exporting a CSV.';
      }
      final trialsFile = await _logger.writeFieldTrials(fieldTrials);
      await SharePlus.instance.share(
        ShareParams(
          files: [file.toXFile(), trialsFile.toXFile()],
          subject: 'Ghost Hunter experiment export',
          text:
              'RSSI samples, detector states, session settings, and field-trial outcomes exported by Ghost Hunter.',
        ),
      );
      return null;
    } catch (error) {
      return 'The CSV could not be shared: $error';
    } finally {
      isLogOperationBusy = false;
      _notify();
    }
  }

  void startCalibration() {
    if (isCalibrating || !isMonitoring || isSignalStale) {
      if (!isMonitoring || isSignalStale) {
        errorMessage = 'Connect to WiFi and restore the live signal first.';
        _notify();
      }
      return;
    }
    errorMessage = null;
    _calibrationSamples.clear();
    _calibrationStartedAt = DateTime.now();
    _calibrationEndsAt = _calibrationStartedAt!.add(calibrationDuration);
    _calibrationTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (calibrationRemaining == Duration.zero) {
        unawaited(_finishCalibration());
      } else {
        _notify();
      }
    });
    _notify();
  }

  void cancelCalibration() {
    _clearCalibrationRun();
    _notify();
  }

  Future<void> _finishCalibration() async {
    _calibrationTimer?.cancel();
    _calibrationTimer = null;
    _calibrationEndsAt = null;
    final minimumSamples = settings.windowSize;
    if (_calibrationSamples.length < minimumSamples) {
      errorMessage =
          'Calibration received ${_calibrationSamples.length} readings but needs at least $minimumSamples. Check the connection and try again.';
      _calibrationStartedAt = null;
      _calibrationSamples.clear();
      _notify();
      return;
    }
    calibration = Calibration.fromRollingWindows(
      _calibrationSamples,
      windowSize: settings.windowSize,
      calibratedAt: _calibrationStartedAt,
    );
    _calibrationStartedAt = null;
    _calibrationSamples.clear();
    _syncDetectorConfig();
    try {
      await _preferences.saveCalibration(calibration!);
    } catch (error) {
      errorMessage = 'Calibration worked but could not be saved: $error';
    }
    _notify();
  }

  void startAudit() {
    if (isAuditing || !isMonitoring || isSignalStale) {
      if (!isMonitoring || isSignalStale) {
        errorMessage = 'Connect to WiFi and restore the live signal first.';
        _notify();
      }
      return;
    }
    errorMessage = null;
    _auditStartedAt = DateTime.now();
    _auditEndsAt = _auditStartedAt!.add(auditDuration);
    _auditSamples = 0;
    _auditChangedReadings = 0;
    _auditLastRssi = null;
    _auditTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (auditRemaining == Duration.zero) {
        unawaited(_finishAudit());
      } else {
        _notify();
      }
    });
    _notify();
  }

  void cancelAudit() {
    _clearAuditRun();
    _notify();
  }

  Future<void> _finishAudit() async {
    _auditTimer?.cancel();
    _auditTimer = null;
    final startedAt = _auditStartedAt!;
    _auditStartedAt = null;
    _auditEndsAt = null;
    if (_auditSamples < 2) {
      errorMessage =
          'The signal audit received too few readings. Check WiFi and run it again.';
      _notify();
      return;
    }
    latestAudit = SignalAuditSummary(
      startedAt: startedAt,
      duration: DateTime.now().difference(startedAt),
      sampleCount: _auditSamples,
      changedReadingCount: _auditChangedReadings,
    );
    try {
      await _preferences.saveSignalAudit(latestAudit!);
    } catch (error) {
      errorMessage =
          'The signal audit completed but could not be saved: $error';
    }
    _notify();
  }

  void setWindowSize(double value) {
    settings = settings.copyWith(windowSize: value.round());
    _saveSettingsAndSyncDetector();
  }

  void setSensitivity(double value) {
    final multiplier = 8 - (value.clamp(0, 100) / 100 * 6);
    settings = settings.copyWith(thresholdMultiplier: multiplier);
    _saveSettingsAndSyncDetector();
  }

  void setHoldSeconds(double value) {
    settings = settings.copyWith(holdSeconds: value.round());
    _saveSettingsAndSyncDetector();
  }

  void setAlertsEnabled(bool value) {
    settings = settings.copyWith(alertsEnabled: value);
    _saveSettingsAndSyncDetector();
  }

  void setVisualTheme(GhostHunterVisualTheme value) {
    if (settings.visualTheme == value) {
      return;
    }
    settings = settings.copyWith(visualTheme: value);
    _visualThemeNotifier.value = value;
    _saveSettingsAndSyncDetector();
  }

  void setTrialOutcome(String scenarioId, int runIndex, TrialOutcome outcome) {
    fieldTrials.setOutcome(scenarioId, runIndex, outcome);
    _persist(_preferences.saveFieldTrials(fieldTrials), 'Field trial result');
    _notify();
  }

  void _saveSettingsAndSyncDetector() {
    _syncDetectorConfig();
    _persist(_preferences.saveSettings(settings), 'Detector setting');
    _notify();
  }

  void _persist(Future<void> operation, String label) {
    unawaited(
      operation.then<void>(
        (_) {},
        onError: (Object error, StackTrace stackTrace) {
          errorMessage = '$label could not be saved: $error';
          _notify();
        },
      ),
    );
  }

  void _startFreshnessTimer() {
    _freshnessTimer ??= Timer.periodic(const Duration(seconds: 1), (_) {
      if (isSignalStale && (isCalibrating || isAuditing)) {
        _interruptTimedRuns();
        errorMessage =
            'The active measurement stopped because WiFi readings became stale. Restore the signal and start again.';
      }
      _notify();
    });
  }

  void _interruptTimedRuns() {
    _clearCalibrationRun();
    _clearAuditRun();
  }

  void _clearCalibrationRun() {
    _calibrationTimer?.cancel();
    _calibrationTimer = null;
    _calibrationStartedAt = null;
    _calibrationEndsAt = null;
    _calibrationSamples.clear();
  }

  void _clearAuditRun() {
    _auditTimer?.cancel();
    _auditTimer = null;
    _auditStartedAt = null;
    _auditEndsAt = null;
    _auditLastRssi = null;
    _auditSamples = 0;
    _auditChangedReadings = 0;
  }

  void _syncDetectorConfig() {
    _detector.updateConfig(
      DetectorConfig(
        windowSize: settings.windowSize,
        threshold: threshold,
        presenceHold: Duration(seconds: settings.holdSeconds),
      ),
    );
  }

  Future<void> _sendPresenceAlert() async {
    await SystemSound.play(SystemSoundType.alert);
    await HapticFeedback.vibrate();
  }

  Duration _remaining(DateTime? end) {
    if (end == null) {
      return Duration.zero;
    }
    final remaining = end.difference(DateTime.now());
    return remaining.isNegative ? Duration.zero : remaining;
  }

  String _permissionDescription(PermissionStatus status) {
    if (status.isGranted || status.isLimited) {
      return 'Location access granted';
    }
    if (status.isPermanentlyDenied || status.isRestricted) {
      return 'Location access blocked in Android settings';
    }
    return 'Location access denied';
  }

  String _friendlySignalError(Object error) {
    final detail = error.toString().replaceFirst('Bad state: ', '');
    return 'No connected WiFi signal is available. Connect to a router or hotspot, then retry. ($detail)';
  }

  void clearError() {
    errorMessage = null;
    _notify();
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _interruptTimedRuns();
    _freshnessTimer?.cancel();
    _visualThemeNotifier.dispose();
    unawaited(_subscription?.cancel());
    unawaited(_signalSource.dispose());
    unawaited(_logger.dispose());
    super.dispose();
  }
}

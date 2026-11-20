import 'signal_sample.dart';

abstract class SignalSource {
  Stream<SignalSample> get samples;

  bool get isRunning;

  Future<void> start();

  Future<void> stop();

  Future<void> dispose();
}

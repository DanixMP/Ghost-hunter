class SignalSample {
  const SignalSample({
    required this.timestamp,
    required this.rssi,
    required this.source,
  });

  final DateTime timestamp;
  final int rssi;
  final String source;
}

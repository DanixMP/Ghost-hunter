String formatClock(DateTime value) {
  final local = value.toLocal();
  return '${twoDigits(local.hour)}:${twoDigits(local.minute)}:${twoDigits(local.second)}';
}

String formatDateTime(DateTime value) {
  final local = value.toLocal();
  return '${local.year}-${twoDigits(local.month)}-${twoDigits(local.day)} ${formatClock(local)}';
}

String formatDurationCompact(Duration? duration) {
  if (duration == null) {
    return '—';
  }
  if (duration.inMilliseconds < 1000) {
    return '${duration.inMilliseconds} ms';
  }
  return '${(duration.inMilliseconds / 1000).toStringAsFixed(1)} s';
}

String twoDigits(int value) => value.toString().padLeft(2, '0');

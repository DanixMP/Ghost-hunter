/// A CSV log that can be exported, independent of where it is stored.
///
/// Native builds write to a file on disk; web builds keep the CSV in memory
/// for download.
abstract class LogDocument {
  /// Filesystem path on native platforms, file name on web.
  String get path;

  Future<bool> exists();
}

import 'package:share_plus/share_plus.dart';

/// A CSV log that can be shared, independent of where it is stored.
///
/// Native builds write to a file on disk; web builds keep the CSV in memory
/// and hand the bytes to the share sheet.
abstract class LogDocument {
  /// Filesystem path on native platforms, file name on web.
  String get path;

  Future<bool> exists();

  XFile toXFile();
}

import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'log_document.dart';

class NativeLogDocument implements LogDocument {
  NativeLogDocument(this.file);

  final File file;
  IOSink? _sink;

  @override
  String get path => file.path;

  @override
  Future<bool> exists() => file.exists();

  void openWithHeader(String header) {
    final sink = file.openWrite();
    sink.writeln(header);
    _sink = sink;
  }

  void writeLine(String line) => _sink?.writeln(line);

  Future<void> close() async {
    final sink = _sink;
    _sink = null;
    if (sink != null) {
      await sink.flush();
      await sink.close();
    }
  }
}

Future<Directory> _logsDirectory({bool create = true}) async {
  final root = await getApplicationDocumentsDirectory();
  final directory = Directory('${root.path}${Platform.pathSeparator}logs');
  if (create) {
    await directory.create(recursive: true);
  }
  return directory;
}

Future<LogDocument?> findLatestLog() async {
  final directory = await _logsDirectory(create: false);
  if (!await directory.exists()) {
    return null;
  }
  final logs = await directory
      .list()
      .where((entity) => entity is File && entity.path.endsWith('.csv'))
      .cast<File>()
      .where((file) => file.path.contains('ghost_hunter_'))
      .toList();
  if (logs.isEmpty) {
    return null;
  }
  logs.sort((left, right) => left.path.compareTo(right.path));
  return NativeLogDocument(logs.last);
}

Future<LogDocument> openLog(String fileName, String header) async {
  final directory = await _logsDirectory();
  final document = NativeLogDocument(
    File('${directory.path}${Platform.pathSeparator}$fileName'),
  );
  document.openWithHeader(header);
  return document;
}

void appendLogLine(LogDocument document, String line) {
  if (document is NativeLogDocument) {
    document.writeLine(line);
  }
}

Future<void> closeLog(LogDocument document) async {
  if (document is NativeLogDocument) {
    await document.close();
  }
}

Future<LogDocument> writeLog(String fileName, String contents) async {
  final directory = await _logsDirectory();
  final file = File('${directory.path}${Platform.pathSeparator}$fileName');
  final sink = file.openWrite();
  sink.write(contents);
  await sink.flush();
  await sink.close();
  return NativeLogDocument(file);
}

Future<void> exportLogs(LogDocument samples, LogDocument trials) async {
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile(samples.path), XFile(trials.path)],
      subject: 'Ghost Hunter experiment export',
      text:
          'RSSI samples, detector states, session settings, and field-trial outcomes exported by Ghost Hunter.',
    ),
  );
}

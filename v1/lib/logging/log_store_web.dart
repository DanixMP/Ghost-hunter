import 'dart:convert';
import 'dart:typed_data';

import 'package:share_plus/share_plus.dart';

import 'log_document.dart';

/// Keeps the CSV in memory because browsers have no writable file system.
/// Sharing hands the bytes to the browser download / share sheet instead.
class WebLogDocument implements LogDocument {
  WebLogDocument(this.name);

  final String name;
  final StringBuffer _buffer = StringBuffer();

  @override
  String get path => name;

  @override
  Future<bool> exists() async => true;

  @override
  XFile toXFile() => XFile.fromData(
    Uint8List.fromList(utf8.encode(_buffer.toString())),
    name: name,
    mimeType: 'text/csv',
  );

  void writeLine(String line) => _buffer.writeln(line);
}

Future<LogDocument?> findLatestLog() async => null;

Future<LogDocument> openLog(String fileName, String header) async {
  final document = WebLogDocument(fileName);
  document.writeLine(header);
  return document;
}

void appendLogLine(LogDocument document, String line) {
  if (document is WebLogDocument) {
    document.writeLine(line);
  }
}

Future<void> closeLog(LogDocument document) async {}

Future<LogDocument> writeLog(String fileName, String contents) async {
  final document = WebLogDocument(fileName);
  document.writeLine(contents);
  return document;
}

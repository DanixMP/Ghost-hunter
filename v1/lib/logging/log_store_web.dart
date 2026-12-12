import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'log_document.dart';

/// Keeps the current CSV in memory until the user downloads it.
class WebLogDocument implements LogDocument {
  WebLogDocument(this.name);

  final String name;
  final StringBuffer _buffer = StringBuffer();

  @override
  String get path => name;

  @override
  Future<bool> exists() async => true;

  void writeLine(String line) => _buffer.writeln(line);

  void _download() {
    final blob = web.Blob(
      [_buffer.toString().toJS].toJS,
      web.BlobPropertyBag(type: 'text/csv;charset=utf-8'),
    );
    final url = web.URL.createObjectURL(blob);
    final link = web.HTMLAnchorElement()
      ..href = url
      ..download = name
      ..style.display = 'none';
    try {
      web.document.body!.appendChild(link);
      link.click();
    } finally {
      link.remove();
      // Let the browser start reading the blob before releasing its URL.
      Timer(const Duration(seconds: 1), () => web.URL.revokeObjectURL(url));
    }
  }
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
  document._buffer.write(contents);
  return document;
}

Future<void> exportLogs(LogDocument samples, LogDocument trials) async {
  (samples as WebLogDocument)._download();
  (trials as WebLogDocument)._download();
}

import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/journal_entry.dart';

class StorageService {
  static Future<File> _getFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/journal_data.json');
  }

  static Future<void> saveEntries(List<JournalEntry> entries) async {
    final file = await _getFile();
    await file.writeAsString(JournalEntry.encode(entries));
  }

  static Future<List<JournalEntry>> loadEntries() async {
    try {
      final file = await _getFile();
      if (await file.exists()) {
        final contents = await file.readAsString();
        return JournalEntry.decode(contents);
      }
      return [];
    } catch (e) {
      return [];
    }
  }
}

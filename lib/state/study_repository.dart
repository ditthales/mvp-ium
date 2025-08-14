import 'package:estudo_mvp/models/study_entry.dart';
import 'package:estudo_mvp/services/storage_service.dart';

class StudyRepository {
  final StorageService storage;
  StudyRepository(this.storage);

  Future<List<StudyEntry>> loadAll() async {
    final json = await storage.readEntriesJson();
    return StudyEntry.listFromJsonString(json);
  }

  Future<void> saveAll(List<StudyEntry> items) async {
    await storage.writeEntriesJson(StudyEntry.listToJsonString(items));
  }
}
import 'package:sshift/data/database/app_database.dart';
import 'package:sshift/data/repositories/drift_attachments_repository.dart';
import 'package:sshift/data/repositories/drift_schedule_repository.dart';

class RecordingScheduleRepository extends DriftScheduleRepository {
  RecordingScheduleRepository(AppDatabase db) : super(db, DriftAttachmentsRepository(db));

  final deleted = <String>[];

  @override
  Future<void> deleteShift(String id) async {
    deleted.add(id);
  }

  @override
  Future<void> deleteEvent(String id) async {
    deleted.add(id);
  }
}

import 'dart:async';

import 'package:estudo_mvp/models/study_entry.dart';
import 'package:estudo_mvp/services/notification_service.dart';
import 'package:estudo_mvp/services/storage_service.dart';
import 'package:estudo_mvp/state/study_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';

class _MockNotification extends Mock implements NotificationService {}

class _MemoryStorage extends StorageService {
  String _json = '[]';
  @override
  Future<String> readEntriesJson() async => _json;
  @override
  Future<void> writeEntriesJson(String json) async {
    _json = json;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    registerFallbackValue(DateTime.now());
  });

  test('add entry saves and schedules one reminder', () async {
    final storage = _MemoryStorage();
    final notification = _MockNotification();

    final container = ProviderContainer(overrides: [
      storageServiceProvider.overrideWithValue(storage),
      notificationServiceProvider.overrideWithValue(notification),
    ]);

    final notifier = container.read(studyEntriesProvider.notifier);

    when(() => notification.scheduleOneShotReview(any(), any())).thenAnswer((_) async {});

    final entry = StudyEntry(
      id: '1',
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      title: 'Cálculo 1',
      tags: const ['calculo'],
      minutes: 30,
      text: 'Derivadas',
    );

    await notifier.addOrUpdate(entry);

    final items = container.read(studyEntriesProvider).value!;
    expect(items.length, 1);
    verify(() => notification.scheduleOneShotReview(any(), any())).called(1);
  });
}
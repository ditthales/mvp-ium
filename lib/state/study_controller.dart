import 'dart:math';

import 'package:estudo_mvp/models/study_entry.dart';
import 'package:estudo_mvp/services/ai_suggestion_service.dart';
import 'package:estudo_mvp/services/notification_service.dart';
import 'package:estudo_mvp/services/storage_service.dart';
import 'package:estudo_mvp/state/study_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final storageServiceProvider = Provider<StorageService>((ref) => throw UnimplementedError('Provide StorageService'));
final repositoryProvider = Provider<StudyRepository>((ref) => StudyRepository(ref.watch(storageServiceProvider)));
final notificationServiceProvider = Provider<NotificationService>((ref) => throw UnimplementedError('Provide NotificationService'));
final aiSuggestionProvider = Provider<AISuggestionService>((ref) => AISuggestionService());

final studyEntriesProvider = AsyncNotifierProvider<StudyEntriesNotifier, List<StudyEntry>>(
  StudyEntriesNotifier.new,
);

class StudyEntriesNotifier extends AsyncNotifier<List<StudyEntry>> {
  @override
  Future<List<StudyEntry>> build() async {
    final repo = ref.read(repositoryProvider);
    return repo.loadAll();
  }

  Future<void> addOrUpdate(StudyEntry entry) async {
    final current = state.valueOrNull ?? [];
    final updated = [...current];
    final idx = updated.indexWhere((e) => e.id == entry.id);
    if (idx >= 0) {
      updated[idx] = entry;
    } else {
      updated.add(entry);
    }
    updated.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    state = AsyncData(updated);
    await ref.read(repositoryProvider).saveAll(updated);

    await _scheduleReviewIfNeeded(updated);
  }

  Future<void> remove(String id) async {
    final current = state.valueOrNull ?? [];
    final updated = current.where((e) => e.id != id).toList();
    state = AsyncData(updated);
    await ref.read(repositoryProvider).saveAll(updated);
  }

  Future<void> _scheduleReviewIfNeeded(List<StudyEntry> entries) async {
    if (entries.isEmpty) return;
    final lastByTag = <String, DateTime>{};
    for (final e in entries) {
      for (final t in e.tags) {
        final last = lastByTag[t];
        if (last == null || e.createdAt.isAfter(last)) {
          lastByTag[t] = e.createdAt;
        }
      }
    }
    if (lastByTag.isEmpty) return;
    final now = DateTime.now();
    String? chosen;
    int maxDays = -1;
    lastByTag.forEach((tag, last) {
      final days = now.difference(last).inDays;
      if (days > maxDays) {
        maxDays = days;
        chosen = tag;
      }
    });
    final tag = chosen!;
    DateTime when = DateTime(now.year, now.month, now.day, 18);
    if (when.isBefore(now)) {
      when = now.add(Duration(minutes: max(5, 60 - now.minute) + 2));
    }
    // Ensure timezone data is initialized before scheduling
    await ensureTimeZoneInit();
    await ref.read(notificationServiceProvider).scheduleOneShotReview(tag, when);
  }
}
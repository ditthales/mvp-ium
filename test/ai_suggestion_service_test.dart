import 'package:estudo_mvp/services/ai_suggestion_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AISuggestionService', () {
    final service = AISuggestionService();

    test('suggests tags from known keywords and builds title', () async {
      final s = await service.suggest(text: 'Estudando flutter e dart widgets');
      expect(s.tags, containsAll(['flutter', 'dart']));
      expect(s.title.toLowerCase(), contains('estudo'));
    });

    test('fallback tags from text when no keywords', () async {
      final s = await service.suggest(text: 'Revisão de mapas mentais e organização');
      expect(s.tags.length, greaterThan(0));
      expect(s.title.isNotEmpty, true);
    });
  });
}
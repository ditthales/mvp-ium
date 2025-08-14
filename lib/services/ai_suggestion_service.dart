class AISuggestionService {
  Future<Suggestion> suggest({String? text, String? imagePath}) async {
    // Simulate latency
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final normalized = (text ?? '').toLowerCase();

    final keywords = <String>[
      'matemática', 'calculo', 'algebra',
      'português', 'redação', 'gramática',
      'física', 'química', 'biologia',
      'história', 'geografia', 'inglês', 'programação', 'flutter', 'dart', 'estatística', 'algoritmos'
    ];

    final found = keywords.where((k) => normalized.contains(k)).toList();

    // Build title first
    String title;
    if (found.isNotEmpty) {
      final first = found.first;
      title = 'Estudo de ${first[0].toUpperCase()}${first.substring(1)}';
    } else if ((text ?? '').trim().isNotEmpty) {
      title = _titleFromText(text!.trim());
    } else if (imagePath != null) {
      title = 'Registro de estudo';
    } else {
      title = 'Estudo rápido';
    }

    // Mock description
    final description = _buildDescription(text: text, imagePath: imagePath, keywords: found);

    // Build tags: prefer detected keywords; otherwise if an image exists, pick deterministic tags from a pool; else fallback generic
    List<String> tags;
    if (found.isNotEmpty) {
      tags = found;
    } else if (imagePath != null) {
      tags = _tagsFromImage(imagePath);
    } else {
      tags = ['estudo'];
    }

    // Sanitize tags: lowercase, unique, non-empty, and not equal to the title
    final titleLower = title.toLowerCase();
    tags = tags
        .map((t) => t.trim().toLowerCase())
        .where((t) => t.isNotEmpty && t != titleLower)
        .toSet()
        .toList();

    return Suggestion(title: title, description: description, tags: tags);
  }

  List<String> _tagsFromImage(String imagePath) {
    // Deterministically generate 2-3 subject-like tags from a pool based on the imagePath hash
    final pool = <String>[
      'calculo', 'física', 'programação', 'química', 'biologia', 'história', 'geografia', 'inglês', 'matemática', 'estatística', 'algoritmos'
    ];
    var h = imagePath.hashCode.abs();
    final count = 2 + (h % 2); // 2 or 3 tags
    final selected = <String>[];
    for (var i = 0; i < count; i++) {
      h = (h * 31 + i) & 0x7fffffff;
      selected.add(pool[h % pool.length]);
    }
    return selected.toSet().toList();
  }

  String _titleFromText(String text) {
    final firstLine = text.split('\n').first.trim();
    if (firstLine.isEmpty) return 'Estudo rápido';
    if (firstLine.length <= 30) return firstLine[0].toUpperCase() + firstLine.substring(1);
    return firstLine.substring(0, 30) + '…';
  }

  String _buildDescription({String? text, String? imagePath, List<String>? keywords}) {
    if (text != null && text.trim().isNotEmpty) {
      final first = text.trim().split('\n').first;
      return first.length > 120 ? first.substring(0, 120) + '…' : first;
    }
    if ((keywords ?? []).isNotEmpty) {
      final k = (keywords ?? []).take(3).join(', ');
      return 'Conteúdos detectados: $k.';
    }
    if (imagePath != null) {
      return 'Resumo gerado automaticamente a partir da imagem.';
    }
    return 'Resumo do estudo.';
  }
}

class Suggestion {
  final String title;
  final String description;
  final List<String> tags;
  Suggestion({required this.title, required this.description, required this.tags});
}
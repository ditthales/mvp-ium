import 'dart:io';

import 'package:estudo_mvp/models/study_entry.dart';
import 'package:estudo_mvp/state/study_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _textCtrl = TextEditingController();
  final _titleCtrl = TextEditingController();
  final _tagCtrl = TextEditingController();
  final _uuid = const Uuid();
  String? _imagePath;
  int _minutes = 25;
  bool _saving = false;

  @override
  void dispose() {
    _textCtrl.dispose();
    _titleCtrl.dispose();
    _tagCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final xfile = await picker.pickImage(source: source, imageQuality: 85);
    if (xfile == null) return;
    final storage = ref.read(storageServiceProvider);
    final savedPath = await storage.saveImage(File(xfile.path));
    setState(() => _imagePath = savedPath);
    // Auto-suggest after capturing the photo
    await _suggest();
  }

  Future<void> _suggest() async {
    final s = await ref.read(aiSuggestionProvider).suggest(text: _textCtrl.text, imagePath: _imagePath);
    // Always use AI results; user won't edit title/description manually
    _titleCtrl.text = s.title;
    _textCtrl.text = s.description;
    _tagCtrl.text = s.tags.join(', ');
    setState(() {});
  }

  List<String> _parseTags(String raw, String title) {
    final titleLower = title.trim().toLowerCase();
    final tags = raw
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .map((e) => e.toLowerCase())
        .where((e) => e != titleLower)
        .toSet()
        .toList();
    return tags;
  }

  Future<void> _save() async {
    if (_saving) return;
    if (_imagePath == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tire uma foto para registrar.')));
      }
      return;
    }
    setState(() => _saving = true);
    try {
      var title = _titleCtrl.text.trim();
      var tags = _parseTags(_tagCtrl.text, title);
      // Ensure we have AI data if something is missing
      if (title.isEmpty || tags.isEmpty || _textCtrl.text.trim().isEmpty) {
        final s = await ref.read(aiSuggestionProvider).suggest(text: _textCtrl.text, imagePath: _imagePath);
        if (title.isEmpty) title = s.title;
        if (tags.isEmpty) {
          tags = _parseTags(s.tags.join(', '), title);
          _tagCtrl.text = tags.join(', ');
        }
        if (_textCtrl.text.trim().isEmpty) _textCtrl.text = s.description;
      }

      final entry = StudyEntry(
        id: _uuid.v4(),
        createdAt: DateTime.now(),
        title: title.isEmpty ? 'Estudo rápido' : title,
        tags: tags,
        minutes: _minutes,
        text: _textCtrl.text.trim().isEmpty ? null : _textCtrl.text.trim(),
        imagePath: _imagePath,
      );
      await ref.read(studyEntriesProvider.notifier).addOrUpdate(entry);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Estudo salvo')));
        _reset();
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _reset() {
    _textCtrl.clear();
    _titleCtrl.clear();
    _tagCtrl.clear();
    _imagePath = null;
    _minutes = 25;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    // First screen: only a big camera button to register activity
    if (_imagePath == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Registrar atividade')),
        body: Center(
          child: SizedBox(
            width: 280,
            height: 56,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.camera_alt, size: 24),
              label: const Text('Registrar atividade'),
              onPressed: () => _pickImage(ImageSource.camera),
            ),
          ),
        ),
      );
    }

    // After photo: show AI-generated data. User can edit title, description and tags; and set the time.
    return Scaffold(
      appBar: AppBar(title: const Text('Confirmar registro')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(File(_imagePath!), height: 200, fit: BoxFit.cover),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(labelText: 'Título'),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _textCtrl,
              decoration: const InputDecoration(labelText: 'Descrição'),
              maxLines: 5,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _tagCtrl,
              decoration: const InputDecoration(
                labelText: 'Tags (separadas por vírgula)',
                hintText: 'ex.: calculo, física, programação',
              ),
            ),
            const SizedBox(height: 16),
            Text('Duração: $_minutes min'),
            Slider(
              value: _minutes.toDouble(),
              min: 5,
              max: 180,
              divisions: 35,
              label: '$_minutes',
              onChanged: (v) => setState(() => _minutes = v.round()),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _saving ? null : _save,
                icon: const Icon(Icons.save),
                label: Text(_saving ? 'Salvando...' : 'Salvar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
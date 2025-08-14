import 'dart:io';

import 'package:estudo_mvp/models/study_entry.dart';
import 'package:estudo_mvp/state/study_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class TimelinePage extends ConsumerWidget {
  const TimelinePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncEntries = ref.watch(studyEntriesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Histórico')),
      body: asyncEntries.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Erro: $e')),
        data: (entries) {
          if (entries.isEmpty) {
            return const Center(child: Text('Nada por aqui ainda. Registre seu primeiro estudo.'));
          }
          return ListView.builder(
            itemCount: entries.length,
            itemBuilder: (context, index) {
              final e = entries[index];
              return _EntryTile(entry: e);
            },
          );
        },
      ),
    );
  }
}

class _EntryTile extends ConsumerWidget {
  final StudyEntry entry;
  const _EntryTile({required this.entry});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = DateFormat('dd/MM/yyyy HH:mm').format(entry.createdAt);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: ListTile(
        leading: entry.imagePath != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.file(
                  File(entry.imagePath!),
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                ),
              )
            : CircleAvatar(child: Text(entry.title.isNotEmpty ? entry.title[0].toUpperCase() : 'E')),
        title: Text(entry.title.isEmpty ? 'Estudo' : entry.title),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$date • ${entry.minutes} min'),
            const SizedBox(height: 4),
            if (entry.tags.isNotEmpty)
              Wrap(
                spacing: 4,
                runSpacing: -8,
                children: entry.tags.map((t) => Chip(label: Text(t), visualDensity: VisualDensity.compact)).toList(),
              ),
            if ((entry.text ?? '').isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                entry.text!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ]
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline),
          onPressed: () async {
            final confirm = await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Excluir registro?'),
                content: const Text('Isso não pode ser desfeito.'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
                  ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Excluir')),
                ],
              ),
            );
            if (confirm == true) {
              await ref.read(studyEntriesProvider.notifier).remove(entry.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Registro removido')));
              }
            }
          },
        ),
      ),
    );
  }
}
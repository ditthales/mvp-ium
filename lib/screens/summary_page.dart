import 'package:estudo_mvp/state/study_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SummaryPage extends ConsumerWidget {
  const SummaryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncEntries = ref.watch(studyEntriesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Resumo')),
      body: asyncEntries.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Erro: $e')),
        data: (entries) {
          final totalMin = entries.fold<int>(0, (acc, e) => acc + e.minutes);
          final totalHours = (totalMin / 60).toStringAsFixed(1);
          final days = entries.map((e) => DateTime(e.createdAt.year, e.createdAt.month, e.createdAt.day)).toSet().length;

          final perTag = <String, int>{};
          for (final e in entries) {
            for (final t in e.tags) {
              perTag[t] = (perTag[t] ?? 0) + e.minutes;
            }
          }
          final topTags = perTag.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  _StatCard(title: 'Horas', value: totalHours),
                  const SizedBox(width: 12),
                  _StatCard(title: 'Dias', value: '$days'),
                ],
              ),
              const SizedBox(height: 16),
              const Text('Por tag', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              if (topTags.isEmpty)
                const Text('Sem tags ainda')
              else
                Wrap(
                  spacing: 8,
                  runSpacing: -8,
                  children: topTags
                      .map((e) => Chip(
                            label: Text('${e.key} • ${(e.value / 60).toStringAsFixed(1)}h'),
                          ))
                      .toList(),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  const _StatCard({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
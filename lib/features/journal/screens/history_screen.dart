import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/empty_state_widget.dart';
import '../providers/journal_providers.dart';
import '../widgets/journal_card.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final journalAsync = ref.watch(journalProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Journal'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.canPop() ? context.pop() : context.go('/'),
        ),
      ),
      body: journalAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(
            color: AppColors.primary,
            strokeWidth: 2,
          ),
        ),
        error: (e, _) => EmptyStateWidget(
          message: 'Failed to load journal.\n$e',
          icon: Icons.error_outline_rounded,
        ),
        data: (entries) {
          if (entries.isEmpty) {
            return const EmptyStateWidget(
              message: 'No reflections yet.\nStart a session to begin.',
              icon: Icons.auto_stories_rounded,
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
            itemCount: entries.length,
            itemBuilder: (context, i) => JournalCard(entry: entries[i]),
          );
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/empty_state_widget.dart';
import '../providers/ambience_providers.dart';
import '../widgets/ambience_card.dart';
import '../widgets/tag_filter_chips.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filteredAsync = ref.watch(filteredAmbiencesProvider);
    final query = ref.watch(searchQueryProvider);
    final tag = ref.watch(selectedTagProvider);
    final hasFilter = query.isNotEmpty || tag != null;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            // Header — plain SliverToBoxAdapter, no FlexibleSpaceBar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 28, 16, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ArvyaX',
                            style: Theme.of(context)
                                .textTheme
                                .headlineLarge
                                ?.copyWith(
                                  letterSpacing: -0.8,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Find your space',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: AppColors.textHint),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => context.push('/history'),
                      icon: const Icon(
                        Icons.auto_stories_outlined,
                        color: AppColors.textSecondary,
                        size: 22,
                      ),
                      tooltip: 'Journal',
                    ),
                  ],
                ),
              ),
            ),

            // Search bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 20, 22, 14),
                child: _SearchBar(ref: ref),
              ),
            ),

            // Filter chips
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(bottom: 22),
                child: TagFilterChips(),
              ),
            ),

            // Grid or empty state
            filteredAsync.when(
              loading: () => const SliverFillRemaining(
                child: Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primary,
                    strokeWidth: 2,
                  ),
                ),
              ),
              error: (e, _) => const SliverFillRemaining(
                child: EmptyStateWidget(
                  message:
                      'Could not load ambiences.\nPlease restart the app.',
                  icon: Icons.error_outline_rounded,
                ),
              ),
              data: (ambiences) {
                if (ambiences.isEmpty) {
                  return SliverFillRemaining(
                    child: EmptyStateWidget(
                      message: 'No ambiences found',
                      icon: Icons.search_off_rounded,
                      actionLabel: hasFilter ? 'Clear filters' : null,
                      onAction: hasFilter
                          ? () {
                              ref.read(searchQueryProvider.notifier).state =
                                  '';
                              ref.read(selectedTagProvider.notifier).state =
                                  null;
                            }
                          : null,
                    ),
                  );
                }
                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(22, 0, 22, 120),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate(
                      (ctx, i) => AmbienceCard(ambience: ambiences[i]),
                      childCount: ambiences.length,
                    ),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 14,
                      crossAxisSpacing: 14,
                      childAspectRatio: 0.75,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchBar extends StatefulWidget {
  final WidgetRef ref;
  const _SearchBar({required this.ref});

  @override
  State<_SearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends State<_SearchBar> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.ref.read(searchQueryProvider),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasText = widget.ref.watch(searchQueryProvider).isNotEmpty;
    return TextField(
      controller: _controller,
      onChanged: (v) =>
          widget.ref.read(searchQueryProvider.notifier).state = v,
      decoration: InputDecoration(
        hintText: 'Search ambiences…',
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: AppColors.textHint,
          size: 19,
        ),
        suffixIcon: hasText
            ? IconButton(
                onPressed: () {
                  _controller.clear();
                  widget.ref.read(searchQueryProvider.notifier).state = '';
                },
                icon: const Icon(
                  Icons.close_rounded,
                  size: 17,
                  color: AppColors.textHint,
                ),
              )
            : null,
      ),
    );
  }
}

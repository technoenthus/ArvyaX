import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/journal_entry.dart';
import '../../player/providers/session_provider.dart';
import '../providers/journal_providers.dart';

const _moods = ['Calm', 'Grounded', 'Energized', 'Sleepy'];
const _moodIcons = {
  'Calm': '🌊',
  'Grounded': '🌿',
  'Energized': '⚡',
  'Sleepy': '🌙',
};

class ReflectionScreen extends ConsumerStatefulWidget {
  const ReflectionScreen({super.key});

  @override
  ConsumerState<ReflectionScreen> createState() => _ReflectionScreenState();
}

class _ReflectionScreenState extends ConsumerState<ReflectionScreen> {
  final _controller = TextEditingController();
  String? _selectedMood;
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final session = ref.read(sessionProvider);
    final text = _controller.text.trim();
    final mood = _selectedMood;

    if (text.isEmpty || mood == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Add a reflection and pick a mood first'),
          backgroundColor: AppColors.surfaceVariant,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    setState(() => _saving = true);
    HapticFeedback.lightImpact();

    final entry = JournalEntry(
      id: const Uuid().v4(),
      createdAt: DateTime.now(),
      ambienceId: session.ambienceId ?? '',
      ambienceTitle: session.ambienceTitle,
      mood: mood,
      text: text,
    );

    await ref.read(journalProvider.notifier).save(entry);
    await ref.read(sessionProvider.notifier).clearSession();

    if (mounted) {
      context.go('/');
      // Push history so the user sees their new entry, with home in back stack
      Future.microtask(() {
        if (mounted) context.push('/history');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'REFLECTION',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textHint,
                          letterSpacing: 1.4,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'What is gently present\nwith you right now?',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          height: 1.3,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),

            // Text field — takes remaining space
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: TextField(
                  controller: _controller,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  keyboardType: TextInputType.multiline,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        height: 1.85,
                      ),
                  decoration: InputDecoration(
                    hintText: 'Let your thoughts settle here…',
                    hintStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppColors.textHint,
                          height: 1.85,
                        ),
                    fillColor: AppColors.surfaceVariant,
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide:
                          const BorderSide(color: AppColors.primary, width: 1),
                    ),
                    contentPadding: const EdgeInsets.all(18),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 22),

            // Mood selector
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'HOW DO YOU FEEL?',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textHint,
                          letterSpacing: 1.3,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: _moods
                        .map(
                          (mood) => Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: mood == _moods.last ? 0 : 10,
                              ),
                              child: _MoodTile(
                                mood: mood,
                                icon: _moodIcons[mood] ?? '',
                                isSelected: _selectedMood == mood,
                                onTap: () =>
                                    setState(() => _selectedMood = mood),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // Save button
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.background,
                        ),
                      )
                    : const Text('Save Reflection'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MoodTile extends StatelessWidget {
  final String mood;
  final String icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _MoodTile({
    required this.mood,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.moodColor(mood);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withValues(alpha: 0.14)
              : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color:
                isSelected ? color.withValues(alpha: 0.4) : Colors.transparent,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(icon, style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 5),
            Text(
              mood,
              style: TextStyle(
                color: isSelected ? color : AppColors.textSecondary,
                fontSize: 11,
                fontWeight:
                    isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

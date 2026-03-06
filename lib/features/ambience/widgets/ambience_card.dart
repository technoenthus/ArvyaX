import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/ambience.dart';

class AmbienceCard extends StatelessWidget {
  final Ambience ambience;

  const AmbienceCard({super.key, required this.ambience});

  @override
  Widget build(BuildContext context) {
    final tagColor = AppTheme.tagColor(ambience.tag);

    return GestureDetector(
      onTap: () => context.push('/ambience/${ambience.id}'),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Background image
            Image.network(
              ambience.imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => _PlaceholderBg(
                color: tagColor,
              ),
            ),
            // Gradient overlay — stronger at bottom
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Color(0xCC0D0F1A),
                  ],
                  stops: [0.35, 1.0],
                ),
              ),
            ),
            // Top-left tag
            Positioned(
              top: 12,
              left: 12,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: tagColor.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(6),
                  border:
                      Border.all(color: tagColor.withValues(alpha: 0.35)),
                ),
                child: Text(
                  ambience.tag.toUpperCase(),
                  style: TextStyle(
                    color: tagColor,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ),
            // Bottom info
            Positioned(
              left: 13,
              right: 13,
              bottom: 13,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    ambience.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.2,
                      height: 1.2,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Icon(
                        Icons.timer_outlined,
                        size: 11,
                        color: Colors.white.withValues(alpha: 0.55),
                      ),
                      const SizedBox(width: 3),
                      Text(
                        ambience.durationLabel,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.55),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaceholderBg extends StatelessWidget {
  final Color color;
  const _PlaceholderBg({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withValues(alpha: 0.25),
            AppColors.surfaceVariant,
          ],
        ),
      ),
    );
  }
}

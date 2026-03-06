import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class SeekBar extends StatefulWidget {
  final Duration elapsed;
  final Duration total;
  final ValueChanged<Duration>? onSeek;

  const SeekBar({
    super.key,
    required this.elapsed,
    required this.total,
    this.onSeek,
  });

  @override
  State<SeekBar> createState() => _SeekBarState();
}

class _SeekBarState extends State<SeekBar> {
  double? _dragValue;

  String _format(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.total.inSeconds.toDouble();
    final current = _dragValue ?? widget.elapsed.inSeconds.toDouble();
    final progress = total == 0 ? 0.0 : (current / total).clamp(0.0, 1.0);

    return Column(
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 3,
            activeTrackColor: AppColors.primary,
            inactiveTrackColor: AppColors.divider,
            thumbColor: AppColors.primary,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
            overlayColor: AppColors.primary.withValues(alpha: 0.15),
          ),
          child: Slider(
            value: progress,
            onChangeStart: (_) {
              setState(() => _dragValue = current);
            },
            onChanged: (v) {
              setState(() => _dragValue = v * total);
            },
            onChangeEnd: (v) {
              widget.onSeek?.call(
                Duration(seconds: (v * total).round()),
              );
              setState(() => _dragValue = null);
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _format(
                  Duration(seconds: (_dragValue ?? widget.elapsed.inSeconds).round()),
                ),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
              ),
              Text(
                _format(widget.total),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

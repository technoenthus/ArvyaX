class SessionState {
  final String? ambienceId;
  final String ambienceTitle;
  final bool isActive;
  final bool isPlaying;
  final Duration elapsed;
  final Duration total;
  final bool isCompleted;
  final bool hasAudioError;

  const SessionState({
    this.ambienceId,
    this.ambienceTitle = '',
    this.isActive = false,
    this.isPlaying = false,
    this.elapsed = Duration.zero,
    this.total = Duration.zero,
    this.isCompleted = false,
    this.hasAudioError = false,
  });

  factory SessionState.initial() => const SessionState();

  bool get showMiniPlayer => isActive && !isCompleted;

  double get progress {
    if (total.inSeconds == 0) return 0;
    return (elapsed.inSeconds / total.inSeconds).clamp(0.0, 1.0);
  }

  SessionState copyWith({
    String? ambienceId,
    String? ambienceTitle,
    bool? isActive,
    bool? isPlaying,
    Duration? elapsed,
    Duration? total,
    bool? isCompleted,
    bool? hasAudioError,
  }) {
    return SessionState(
      ambienceId: ambienceId ?? this.ambienceId,
      ambienceTitle: ambienceTitle ?? this.ambienceTitle,
      isActive: isActive ?? this.isActive,
      isPlaying: isPlaying ?? this.isPlaying,
      elapsed: elapsed ?? this.elapsed,
      total: total ?? this.total,
      isCompleted: isCompleted ?? this.isCompleted,
      hasAudioError: hasAudioError ?? this.hasAudioError,
    );
  }

  Map<String, dynamic> toMap() => {
        'ambienceId': ambienceId,
        'ambienceTitle': ambienceTitle,
        'isActive': isActive,
        'isPlaying': isPlaying,
        'elapsedSeconds': elapsed.inSeconds,
        'totalSeconds': total.inSeconds,
      };

  factory SessionState.fromMap(Map<dynamic, dynamic> map) {
    return SessionState(
      ambienceId: map['ambienceId'] as String?,
      ambienceTitle: map['ambienceTitle'] as String? ?? '',
      isActive: map['isActive'] as bool? ?? false,
      isPlaying: false, // always start paused on restore
      elapsed: Duration(seconds: map['elapsedSeconds'] as int? ?? 0),
      total: Duration(seconds: map['totalSeconds'] as int? ?? 0),
    );
  }
}

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import '../../../data/models/ambience.dart';
import '../../../data/models/session_state.dart';
import '../../../data/repositories/session_repository.dart';

final sessionProvider =
    NotifierProvider<SessionNotifier, SessionState>(SessionNotifier.new);

class SessionNotifier extends Notifier<SessionState> {
  AudioPlayer? _audioPlayer;
  Timer? _timer;
  final _repo = SessionRepository();

  @override
  SessionState build() {
    ref.onDispose(_dispose);
    _tryRestoreSession();
    return SessionState.initial();
  }

  Future<void> _tryRestoreSession() async {
    final saved = await _repo.load();
    if (saved != null && saved.isActive) {
      state = saved;
    }
  }

  Future<void> startSession(Ambience ambience) async {
    _timer?.cancel();
    await _audioPlayer?.dispose();

    state = SessionState(
      ambienceId: ambience.id,
      ambienceTitle: ambience.title,
      isActive: true,
      isPlaying: true,
      elapsed: Duration.zero,
      total: ambience.duration,
    );

    _audioPlayer = AudioPlayer();
    bool audioLoaded = false;

    try {
      // On web, just_audio's setAsset internally prepends 'assets/'
      // so we pass the path without that prefix on web.
      final assetPath = kIsWeb
          ? 'audio/ambient_loop.mp3'
          : 'assets/audio/ambient_loop.mp3';
      await _audioPlayer!.setAsset(assetPath);
      await _audioPlayer!.setLoopMode(LoopMode.one);
      await _audioPlayer!.play();
      audioLoaded = true;
    } catch (_) {
      audioLoaded = false;
    }

    if (!audioLoaded) {
      state = state.copyWith(hasAudioError: true);
    }

    _startTimer();
    await _repo.save(state);
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!state.isPlaying) return;
      final newElapsed = state.elapsed + const Duration(seconds: 1);
      if (newElapsed >= state.total) {
        _completeSession();
      } else {
        state = state.copyWith(elapsed: newElapsed);
        _repo.save(state);
      }
    });
  }

  void togglePlayPause() {
    if (!state.isActive) return;
    if (state.isPlaying) {
      _audioPlayer?.pause();
      state = state.copyWith(isPlaying: false);
    } else {
      _audioPlayer?.play();
      state = state.copyWith(isPlaying: true);
    }
    _repo.save(state);
  }

  void seek(Duration position) {
    if (!state.isActive) return;
    final clamped = Duration(
      seconds: position.inSeconds.clamp(0, state.total.inSeconds),
    );
    state = state.copyWith(elapsed: clamped);
    _repo.save(state);
  }

  Future<void> endSession() async {
    await _completeSession();
  }

  Future<void> _completeSession() async {
    _timer?.cancel();
    await _audioPlayer?.stop();
    state = state.copyWith(
      isPlaying: false,
      isCompleted: true,
      elapsed: state.total,
    );
    await _repo.clear();
  }

  Future<void> clearSession() async {
    _timer?.cancel();
    await _audioPlayer?.dispose();
    _audioPlayer = null;
    state = SessionState.initial();
    await _repo.clear();
  }

  void _dispose() {
    _timer?.cancel();
    _audioPlayer?.dispose();
  }
}

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class MusicTrack {
  const MusicTrack({required this.title, required this.assetPath});

  final String title;
  final String assetPath;
}

/// Lifecycle-aware audio controller for 8-bit SFX and looping CC0 adventure BGM.
class AudioService {
  AudioService._();
  static final AudioService instance = AudioService._();

  static const List<MusicTrack> tracks = [
    MusicTrack(
      title: 'Town Theme',
      assetPath: 'audio/music/town_theme.mp3',
    ),
    MusicTrack(
      title: 'It Takes A Hero',
      assetPath: 'audio/music/it_takes_a_hero.mp3',
    ),
    MusicTrack(
      title: 'Adventure 3',
      assetPath: 'audio/music/chiptune_adventure_3.mp3',
    ),
    MusicTrack(
      title: 'Adventure 4',
      assetPath: 'audio/music/chiptune_adventure_4.mp3',
    ),
  ];

  final AudioPlayer _bgmPlayer = AudioPlayer();
  final AudioPlayer _sfxPlayer = AudioPlayer();

  final ValueNotifier<bool> isMuted = ValueNotifier<bool>(false);
  final ValueNotifier<int> currentTrackIndex = ValueNotifier<int>(0);

  bool _bgmStarted = false;
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    try {
      await AudioPlayer.global.setAudioContext(
        AudioContext(
          android: AudioContextAndroid(audioFocus: AndroidAudioFocus.none),
        ),
      );
      await _bgmPlayer.setReleaseMode(ReleaseMode.loop);
    } catch (_) {
      // Safe no-op in headless widget tests where platform channels are absent.
    }
  }

  Future<void> ensureBgmStarted() async {
    if (isMuted.value || _bgmStarted) return;
    await init();
    await _playCurrentTrack();
  }

  Future<void> _playCurrentTrack() async {
    if (isMuted.value) return;
    final track = tracks[currentTrackIndex.value];
    try {
      await _bgmPlayer.stop();
      await _bgmPlayer.setVolume(0.32);
      await _bgmPlayer.play(AssetSource(track.assetPath));
      _bgmStarted = true;
    } catch (_) {
      // Ignore autoplay blocks on web until next user gesture, or test env.
    }
  }

  Future<void> nextTrack() async {
    currentTrackIndex.value = (currentTrackIndex.value + 1) % tracks.length;
    await playTap();
    if (!isMuted.value) {
      await _playCurrentTrack();
    }
  }

  Future<void> toggleMute() async {
    final nextMuted = !isMuted.value;
    isMuted.value = nextMuted;
    try {
      if (nextMuted) {
        await _bgmPlayer.pause();
      } else {
        if (_bgmStarted) {
          await _bgmPlayer.resume();
        } else {
          await _playCurrentTrack();
        }
      }
    } catch (_) {}
  }

  Future<void> handleLifecycleChange(bool paused) async {
    try {
      if (paused) {
        await _bgmPlayer.pause();
      } else if (!isMuted.value && _bgmStarted) {
        await _bgmPlayer.resume();
      }
    } catch (_) {}
  }

  Future<void> _playSfx(String assetPath, {double volume = 0.85}) async {
    if (isMuted.value) return;
    await ensureBgmStarted();
    try {
      await _sfxPlayer.stop();
      await _sfxPlayer.play(AssetSource(assetPath), volume: volume);
    } catch (_) {}
  }

  Future<void> playTap() => _playSfx('audio/sfx/tap.wav', volume: 0.75);
  Future<void> playFlip() => _playSfx('audio/sfx/flip.wav', volume: 0.85);
  Future<void> playMatch() => _playSfx('audio/sfx/match.wav', volume: 0.85);
  Future<void> playStep() => _playSfx('audio/sfx/step.wav', volume: 0.55);
  Future<void> playWrong() => _playSfx('audio/sfx/wrong.wav', volume: 0.80);
  Future<void> playWin() => _playSfx('audio/sfx/win.wav', volume: 0.95);
}

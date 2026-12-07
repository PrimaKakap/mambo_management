//lib/providers/audio_provider.dart
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

class AudioProvider extends ChangeNotifier with WidgetsBindingObserver {
  final AudioPlayer _bgmPlayer = AudioPlayer();

  bool _isPlaying = false;
  bool get isPlaying => _isPlaying;

  bool _isSfxMuted = false;
  bool get isSfxMuted => _isSfxMuted;

  double _bgmVolume = 0.45;
  double get bgmVolume => _bgmVolume;

  double _sfxVolume = 0.80;
  double get sfxVolume => _sfxVolume;

  /// Volume SFX aktual yang siap dipakai saat memutar efek suara karakter
  double get effectiveSfxVolume => _isSfxMuted ? 0.0 : _sfxVolume;

  final String trackTitle =
      'Happy Peaceful Town! - Calm Pretty Game Music by HeatleyBros';
  final String _assetPath =
      'audio/Happy_Peaceful_Town!_Calm_Pretty_Game_Music_by_HeatleyBros.mp3';

  AudioProvider() {
    WidgetsBinding.instance.addObserver(this);
    _initBgm();
  }

  Future<void> _initBgm() async {
    try {
      await _bgmPlayer.setReleaseMode(ReleaseMode.loop);
      await _bgmPlayer.setVolume(_bgmVolume);
      await _bgmPlayer.play(AssetSource(_assetPath));
      _isPlaying = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Gagal memutar BGM: $e');
    }
  }

  Future<void> setBgmVolume(double value) async {
    _bgmVolume = value.clamp(0.0, 1.0);
    await _bgmPlayer.setVolume(_bgmVolume);

    if (_bgmVolume == 0.0 && _isPlaying) {
      await _bgmPlayer.pause();
      _isPlaying = false;
    } else if (_bgmVolume > 0.0 && !_isPlaying) {
      await _bgmPlayer.resume();
      _isPlaying = true;
    }
    notifyListeners();
  }

  void setSfxVolume(double value) {
    _sfxVolume = value.clamp(0.0, 1.0);
    _isSfxMuted = _sfxVolume == 0.0;
    notifyListeners();
  }

  Future<void> toggleBgm() async {
    if (_isPlaying) {
      await _bgmPlayer.pause();
      _isPlaying = false;
    } else {
      if (_bgmVolume == 0.0) {
        _bgmVolume = 0.45;
        await _bgmPlayer.setVolume(_bgmVolume);
      }
      await _bgmPlayer.resume();
      _isPlaying = true;
    }
    notifyListeners();
  }

  void toggleSfxMute() {
    _isSfxMuted = !_isSfxMuted;
    if (!_isSfxMuted && _sfxVolume == 0.0) {
      _sfxVolume = 0.80;
    }
    notifyListeners();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused && _isPlaying) {
      _bgmPlayer.pause();
    } else if (state == AppLifecycleState.resumed && _isPlaying) {
      _bgmPlayer.resume();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _bgmPlayer.dispose();
    super.dispose();
  }
}
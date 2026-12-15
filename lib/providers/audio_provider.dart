// lib/providers/audio_provider.dart
import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../data/database/database_helper.dart';

class AudioProvider extends ChangeNotifier with WidgetsBindingObserver {
  final AudioPlayer _bgmPlayer = AudioPlayer();

  bool _isInitialized = false;
  bool _isPlaying = false;
  bool get isPlaying => _isPlaying;

  bool _isSfxMuted = false;
  bool get isSfxMuted => _isSfxMuted;

  double _bgmVolume = 0.45;
  double get bgmVolume => _bgmVolume;

  double _sfxVolume = 0.80;
  double get sfxVolume => _sfxVolume;

  bool _useCustomBgm = false;
  bool get useCustomBgm => _useCustomBgm;

  String? _customBgmPath;
  String? get customBgmPath => _customBgmPath;

  String? _customBgmName;
  String? get customBgmName => _customBgmName;

  bool get hasCustomBgm =>
      _customBgmPath != null &&
      _customBgmPath!.isNotEmpty &&
      File(_customBgmPath!).existsSync();

  /// Volume SFX aktual yang siap dipakai saat memutar efek suara karakter
  double get effectiveSfxVolume => _isSfxMuted ? 0.0 : _sfxVolume;

  static const String defaultTrackTitle =
      'Happy Peaceful Town! - Calm Pretty Game Music by HeatleyBros';
  static const String _defaultAssetPath =
      'audio/Happy_Peaceful_Town!_Calm_Pretty_Game_Music_by_HeatleyBros.mp3';

  String get trackTitle =>
      (_useCustomBgm && hasCustomBgm && (_customBgmName?.isNotEmpty ?? false))
          ? _customBgmName!
          : defaultTrackTitle;

  AudioProvider() {
    WidgetsBinding.instance.addObserver(this);
    ensureInitialized();
  }

  /// Membaca pengaturan audio dari SQLite dan memutar BGM secara looping
  Future<void> ensureInitialized() async {
    if (_isInitialized) return;
    _isInitialized = true;
    await loadFromDatabaseAndPlay();
  }

  Future<void> loadFromDatabaseAndPlay() async {
    try {
      final settings = await DatabaseHelper.instance.getAppSettings();
      _sfxVolume =
          ((settings['sfx_volume'] as num?)?.toDouble() ?? 0.80).clamp(0.0, 1.0);
      _isSfxMuted = _sfxVolume == 0.0;
      _bgmVolume =
          ((settings['bgm_volume'] as num?)?.toDouble() ?? 0.45).clamp(0.0, 1.0);
      _useCustomBgm = (settings['use_custom_bgm'] as int? ?? 0) == 1;
      _customBgmPath = settings['custom_bgm_path'] as String?;
      _customBgmName = settings['custom_bgm_name'] as String?;

      // Validasi keberadaan file custom jika aktif
      if (_useCustomBgm && !hasCustomBgm) {
        _useCustomBgm = false;
        _customBgmPath = null;
        _customBgmName = null;
        await DatabaseHelper.instance.updateAppSettings({
          'use_custom_bgm': 0,
          'custom_bgm_path': null,
          'custom_bgm_name': null,
        });
      }

      await _playActiveSource();
    } catch (e) {
      debugPrint('Gagal memuat & memutar BGM dari SQLite: $e');
    }
  }

  Future<void> _playActiveSource() async {
    try {
      await _bgmPlayer.stop();
      await _bgmPlayer.setReleaseMode(ReleaseMode.loop);
      await _bgmPlayer.setVolume(_bgmVolume);

      final Source source = (_useCustomBgm && hasCustomBgm)
          ? DeviceFileSource(_customBgmPath!)
          : AssetSource(_defaultAssetPath);

      if (_bgmVolume > 0.0) {
        await _bgmPlayer.play(source);
        _isPlaying = true;
      } else {
        await _bgmPlayer.setSource(source);
        _isPlaying = false;
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Gagal memutar source BGM: $e');
    }
  }

  /// Menyimpan seluruh perubahan audio saat tombol Simpan Pengaturan ditekan
  Future<void> saveAudioSettings({
    required double sfxVolume,
    required double bgmVolume,
    required bool useCustomBgm,
    String? stagedNewFilePath,
    String? stagedNewFileName,
  }) async {
    final prevUseCustom = _useCustomBgm;
    final prevPath = _customBgmPath;

    String? finalCustomPath = _customBgmPath;
    String? finalCustomName = _customBgmName;
    bool sourceChanged = false;

    // Jika user mengunggah lagu baru, hapus file lama lalu salin ke folder internal app
    if (stagedNewFilePath != null && stagedNewFilePath.isNotEmpty) {
      final pickedFile = File(stagedNewFilePath);
      if (await pickedFile.exists()) {
        // 1. Hapus lagu lama dari penyimpanan internal jika ada
        if (prevPath != null && prevPath.isNotEmpty) {
          try {
            final oldFile = File(prevPath);
            if (await oldFile.exists()) {
              await oldFile.delete();
            }
          } catch (e) {
            debugPrint('Gagal menghapus file lagu lama: $e');
          }
        }

        // 2. Salin lagu baru ke getApplicationDocumentsDirectory()
        final appDir = await getApplicationDocumentsDirectory();
        final ext = p.extension(stagedNewFilePath);
        final safeFileName =
            'custom_bgm_${DateTime.now().millisecondsSinceEpoch}$ext';
        final permanentPath = p.join(appDir.path, safeFileName);
        final copiedFile = await pickedFile.copy(permanentPath);

        finalCustomPath = copiedFile.path;
        finalCustomName = (stagedNewFileName != null &&
                stagedNewFileName.trim().isNotEmpty)
            ? stagedNewFileName.trim()
            : p.basename(stagedNewFilePath);
        sourceChanged = true;
      }
    }

    final bool effectiveUseCustom = useCustomBgm &&
        finalCustomPath != null &&
        finalCustomPath.isNotEmpty &&
        File(finalCustomPath).existsSync();

    if (prevUseCustom != effectiveUseCustom || prevPath != finalCustomPath) {
      sourceChanged = true;
    }

    _sfxVolume = sfxVolume.clamp(0.0, 1.0);
    _isSfxMuted = _sfxVolume == 0.0;
    _bgmVolume = bgmVolume.clamp(0.0, 1.0);
    _useCustomBgm = effectiveUseCustom;
    _customBgmPath = finalCustomPath;
    _customBgmName = finalCustomName;

    // 3. Simpan ke SQLite
    await DatabaseHelper.instance.updateAppSettings({
      'sfx_volume': _sfxVolume,
      'bgm_volume': _bgmVolume,
      'use_custom_bgm': _useCustomBgm ? 1 : 0,
      'custom_bgm_path': _customBgmPath,
      'custom_bgm_name': _customBgmName,
    });

    // 4. Terapkan ke AudioPlayer
    if (sourceChanged) {
      await _playActiveSource();
    } else {
      await setBgmVolume(_bgmVolume);
      notifyListeners();
    }
  }

  /// Mengembalikan audio ke lagu & volume default setelah reset data
  Future<void> resetToDefaultAudio() async {
    _sfxVolume = 0.80;
    _isSfxMuted = false;
    _bgmVolume = 0.45;
    _useCustomBgm = false;
    _customBgmPath = null;
    _customBgmName = null;
    await _playActiveSource();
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
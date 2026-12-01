//lib/core/widgets/character/mambo_character.dart
import 'dart:async';
import 'dart:math' as math;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

class MamboCharacter extends StatefulWidget {
  final String defaultAsset;
  final String happyAsset;
  final String silentDefaultAsset;
  final String silentHappyAsset;
  final String sfxAsset;
  final bool isMuted;
  final double size;

  const MamboCharacter({
    super.key,
    this.defaultAsset = 'assets/character/mambo.png',
    this.happyAsset = 'assets/character/mambo_happy.png',
    this.silentDefaultAsset = 'assets/character/mambo_silent.png',
    this.silentHappyAsset = 'assets/character/mambo_happy_silent.png',
    this.sfxAsset = 'audio/mambo_sound_effect.mp3',
    required this.isMuted,
    required this.size,
  });

  @override
  State<MamboCharacter> createState() => _MamboCharacterState();
}

class _MamboCharacterState extends State<MamboCharacter>
    with TickerProviderStateMixin {
  late final AnimationController _wiggleController;
  late final Animation<double> _wiggleAngle;

  late final AnimationController _jumpController;
  late final Animation<double> _jumpOffset;

  late final AnimationController _tapStretchController;
  late final Animation<double> _stretchY;
  late final Animation<double> _stretchX;

  late final AudioPlayer _sfxPlayer;
  Timer? _idleActionTimer;
  bool _isHappy = false;
  bool _isBusy = false;

  @override
  void initState() {
    super.initState();

    _sfxPlayer = AudioPlayer()
      ..setPlayerMode(PlayerMode.lowLatency)
      ..setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(
            isSpeakerphoneOn: false,
            stayAwake: false,
            contentType: AndroidContentType.sonification,
            usageType: AndroidUsageType.game,
            audioFocus: AndroidAudioFocus.none,
          ),
        ),
      );

    _wiggleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _wiggleAngle = Tween<double>(begin: -0.045, end: 0.045).animate(
      CurvedAnimation(parent: _wiggleController, curve: Curves.easeInOutSine),
    );
    _wiggleController.repeat(reverse: true);

    _jumpController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _jumpOffset = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.0, end: -28.0)
            .chain(CurveTween(curve: Curves.easeOutQuad)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween(begin: -28.0, end: 0.0)
            .chain(CurveTween(curve: Curves.easeInQuad)),
        weight: 50,
      ),
    ]).animate(_jumpController);

    _tapStretchController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
    _stretchY = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 0.90)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 22,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 0.90, end: 1.13)
            .chain(CurveTween(curve: Curves.easeOutQuad)),
        weight: 38,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.13, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 40,
      ),
    ]).animate(_tapStretchController);

    _stretchX = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 1.07)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 22,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.07, end: 0.93)
            .chain(CurveTween(curve: Curves.easeOutQuad)),
        weight: 38,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 0.93, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 40,
      ),
    ]).animate(_tapStretchController);

    _startIdleJumpLoop();
  }

  @override
  void didUpdateWidget(covariant MamboCharacter oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Jika user menekan tombol mute saat suara sedang berbunyi, hentikan langsung
    if (!oldWidget.isMuted && widget.isMuted) {
      _sfxPlayer.stop();
    }
  }

  Future<void> _playHappySound() async {
    if (widget.isMuted) return; // Tidak memutar SFX saat mode silent aktif
    try {
      await _sfxPlayer.stop();
      await _sfxPlayer.play(AssetSource(widget.sfxAsset));
    } catch (e) {
      debugPrint('Gagal memutar SFX Mambo: $e');
    }
  }

  void _startIdleJumpLoop() {
    _idleActionTimer?.cancel();
    _idleActionTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
      if (!mounted || _isBusy) return;

      _isBusy = true;
      _wiggleController.stop();
      await Future.delayed(const Duration(milliseconds: 220));
      if (!mounted) return;

      setState(() => _isHappy = true);
      _playHappySound();
      await _jumpController.forward(from: 0.0);

      if (!mounted) return;
      setState(() => _isHappy = false);
      _isBusy = false;
      _wiggleController.repeat(reverse: true);
    });
  }

  Future<void> _handleTap() async {
    if (_isBusy && _tapStretchController.isAnimating) return;

    _isBusy = true;
    _wiggleController.stop();
    _jumpController.reset();

    setState(() => _isHappy = true);
    _playHappySound();
    await _tapStretchController.forward(from: 0.0);

    if (!mounted) return;
    setState(() => _isHappy = false);
    _isBusy = false;
    _wiggleController.repeat(reverse: true);
  }

  String get _currentAsset {
    if (widget.isMuted) {
      return _isHappy ? widget.silentHappyAsset : widget.silentDefaultAsset;
    }
    return _isHappy ? widget.happyAsset : widget.defaultAsset;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(AssetImage(widget.defaultAsset), context);
    precacheImage(AssetImage(widget.happyAsset), context);
    precacheImage(AssetImage(widget.silentDefaultAsset), context);
    precacheImage(AssetImage(widget.silentHappyAsset), context);
  }

  @override
  void dispose() {
    _idleActionTimer?.cancel();
    _sfxPlayer.dispose();
    _wiggleController.dispose();
    _jumpController.dispose();
    _tapStretchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      behavior: HitTestBehavior.translucent,
      child: AnimatedBuilder(
        animation: Listenable.merge([
          _wiggleController,
          _jumpController,
          _tapStretchController,
        ]),
        builder: (context, _) {
          return Transform.translate(
            offset: Offset(0, _jumpOffset.value),
            child: Transform.rotate(
              angle: _wiggleAngle.value * math.pi,
              alignment: Alignment.bottomCenter,
              child: Transform.scale(
                scaleX: _stretchX.value,
                scaleY: _stretchY.value,
                alignment: Alignment.bottomCenter,
                child: Image.asset(
                  _currentAsset,
                  width: widget.size,
                  height: widget.size,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
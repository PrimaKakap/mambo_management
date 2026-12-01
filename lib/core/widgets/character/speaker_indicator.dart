//lib/core/widgets/character/speaker_indicator.dart
import 'package:flutter/material.dart';

class SpeakerIndicator extends StatefulWidget {
  final String assetPath;
  final double size;
  final bool isPlaying;

  const SpeakerIndicator({
    super.key,
    this.assetPath = 'assets/character/speaker.png',
    required this.size,
    required this.isPlaying,
  });

  @override
  State<SpeakerIndicator> createState() => _SpeakerIndicatorState();
}

class _SpeakerIndicatorState extends State<SpeakerIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _beatController;
  late final Animation<double> _stretchY;
  late final Animation<double> _stretchX;

  @override
  void initState() {
    super.initState();
    _beatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
    );

    _stretchY = Tween<double>(begin: 0.94, end: 1.07).animate(
      CurvedAnimation(parent: _beatController, curve: Curves.easeInOutSine),
    );

    _stretchX = Tween<double>(begin: 1.04, end: 0.96).animate(
      CurvedAnimation(parent: _beatController, curve: Curves.easeInOutSine),
    );

    if (widget.isPlaying) {
      _beatController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant SpeakerIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isPlaying != widget.isPlaying) {
      if (widget.isPlaying) {
        _beatController.repeat(reverse: true);
      } else {
        _beatController.animateTo(
          0.5,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
        );
      }
    }
  }

  @override
  void dispose() {
    _beatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _beatController,
      builder: (context, child) {
        final scaleX = widget.isPlaying ? _stretchX.value : 1.0;
        final scaleY = widget.isPlaying ? _stretchY.value : 1.0;

        return Transform.scale(
          scaleX: scaleX,
          scaleY: scaleY,
          alignment: Alignment.bottomCenter,
          child: child,
        );
      },
      child: Image.asset(
        widget.assetPath,
        width: widget.size,
        height: widget.size,
        fit: BoxFit.contain,
      ),
    );
  }
}
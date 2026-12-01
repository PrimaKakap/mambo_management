//lib/core/widgets/cards/scrolling_marquee_text.dart
import 'package:flutter/material.dart';

class ScrollingMarqueeText extends StatefulWidget {
  final String text;
  final TextStyle style;
  final bool isPlaying;

  const ScrollingMarqueeText({
    super.key,
    required this.text,
    required this.style,
    required this.isPlaying,
  });

  @override
  State<ScrollingMarqueeText> createState() => _ScrollingMarqueeTextState();
}

class _ScrollingMarqueeTextState extends State<ScrollingMarqueeText> {
  final ScrollController _scrollController = ScrollController();
  bool _isScrolling = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _manageScroll());
  }

  @override
  void didUpdateWidget(covariant ScrollingMarqueeText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isPlaying != widget.isPlaying) {
      _manageScroll();
    }
  }

  Future<void> _manageScroll() async {
    if (!mounted || !_scrollController.hasClients) return;

    if (!widget.isPlaying) {
      _isScrolling = false;
      _scrollController.jumpTo(0);
      return;
    }

    if (_isScrolling) return;
    _isScrolling = true;

    while (mounted && widget.isPlaying && _scrollController.hasClients) {
      final maxScroll = _scrollController.position.maxScrollExtent;
      if (maxScroll <= 0) break;

      // Jeda sebentar di awal teks
      await Future.delayed(const Duration(milliseconds: 1200));
      if (!mounted || !widget.isPlaying) break;

      // Gerak dari kiri ke kanan (menggulir teks hingga ujung)
      final durationMs = (maxScroll * 28).toInt().clamp(2500, 12000);
      await _scrollController.animateTo(
        maxScroll,
        duration: Duration(milliseconds: durationMs),
        curve: Curves.linear,
      );

      // Jeda sebentar di akhir teks sebelum kembali ke awal
      await Future.delayed(const Duration(milliseconds: 1200));
      if (!mounted || !widget.isPlaying) break;

      _scrollController.jumpTo(0);
    }

    _isScrolling = false;
  }

  @override
  void dispose() {
    _isScrolling = false;
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: SingleChildScrollView(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.only(right: 24),
          child: Text(
            widget.text,
            maxLines: 1,
            softWrap: false,
            style: widget.style,
          ),
        ),
      ),
    );
  }
}
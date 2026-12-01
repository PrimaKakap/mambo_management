//lib/core/widgets/cards/header_card.dart
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../utils/formatters.dart';
import 'scrolling_marquee_text.dart';

class HeaderCard extends StatelessWidget {
  final String songTitle;
  final bool isPlaying;

  const HeaderCard({
    super.key,
    required this.songTitle,
    required this.isPlaying,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.creamSurface : AppColors.brownPrimary;
    final fgColor = isDark ? AppColors.brownPrimary : Colors.white;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mambo Manajemen',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: fgColor,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Manajemen keuangan pribadi anda',
                      style: TextStyle(
                        color: fgColor.withValues(alpha: 0.85),
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  Formatters.shortDate(DateTime.now()),
                  style: TextStyle(
                    color: fgColor,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          // Area Safe Zone Teks Lagu Berjalan
          Row(
            children: [
              Icon(
                isPlaying ? Icons.album_outlined : Icons.pause_circle_outline,
                color: fgColor,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ScrollingMarqueeText(
                  text: isPlaying ? songTitle : '$songTitle (Dijeda)',
                  isPlaying: isPlaying,
                  style: TextStyle(
                    color: fgColor.withValues(alpha: 0.9),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
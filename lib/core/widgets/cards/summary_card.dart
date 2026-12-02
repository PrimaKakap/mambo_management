//lib/core/widgets/cards/summary_card.dart
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../utils/formatters.dart';

class SummaryCard extends StatelessWidget {
  final DateTime selectedDate;
  final double pemasukan;
  final double uangTersisa;
  final double pengeluaran;
  final VoidCallback onPrevDate;
  final VoidCallback onNextDate;
  final VoidCallback? onTapRencana;
  final VoidCallback? onTapRekap;
  final VoidCallback? onTapDetail;

  const SummaryCard({
    super.key,
    required this.selectedDate,
    required this.pemasukan,
    required this.uangTersisa,
    required this.pengeluaran,
    required this.onPrevDate,
    required this.onNextDate,
    this.onTapRencana,
    this.onTapRekap,
    this.onTapDetail,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.brownPrimary : AppColors.creamSurface;
    final cardText = isDark ? Colors.white : AppColors.brownPrimary;
    final tabBg = isDark ? AppColors.creamSurface : AppColors.brownPrimary;
    final tabText = isDark ? AppColors.brownPrimary : Colors.white;

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: onPrevDate,
                      child: Transform.scale(
                        scaleX: -1,
                        child: Icon(Icons.play_arrow, color: cardText, size: 16),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      Formatters.shortDate(selectedDate),
                      style: TextStyle(
                        color: cardText,
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: onNextDate,
                      child: Icon(Icons.play_arrow, color: cardText, size: 16),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatItem(
                      'Pemasukan',
                      Formatters.rupiah(pemasukan),
                      cardText,
                    ),
                    _buildStatItem(
                      'Uang tersisa',
                      Formatters.rupiah(uangTersisa),
                      cardText,
                    ),
                    _buildStatItem(
                      'Pengeluaran',
                      Formatters.rupiah(pengeluaran),
                      cardText,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            color: tabBg,
            padding: const EdgeInsets.symmetric(vertical: 11),
            child: Row(
              children: [
                _buildTabLabel('Rekap', tabText, onTap: onTapRekap),
                Container(width: 1.2, height: 18, color: tabText),
                _buildTabLabel('Rencana', tabText, onTap: onTapRencana),
                Container(width: 1.2, height: 18, color: tabText),
                _buildTabLabel('Detail', tabText, onTap: onTapDetail),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: color.withValues(alpha: 0.9),
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildTabLabel(String title, Color color, {VoidCallback? onTap}) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Center(
            child: Text(
              title,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w700,
                fontSize: 12.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
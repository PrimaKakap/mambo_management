//lib/core/widgets/sheets/category_history_sheet.dart
import 'package:flutter/material.dart';
import '../../../pages/rekap/bloc/rekap_state.dart';
import '../../theme/app_colors.dart';
import '../../utils/formatters.dart';

class CategoryHistorySheet extends StatelessWidget {
  final CategoryRecapSummary summary;
  final String periodLabel;

  const CategoryHistorySheet({
    super.key,
    required this.summary,
    required this.periodLabel,
  });

  static Future<void> show(
    BuildContext context, {
    required CategoryRecapSummary summary,
    required String periodLabel,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (_) => CategoryHistorySheet(
        summary: summary,
        periodLabel: periodLabel,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetBg = isDark ? AppColors.brownDarkBase : AppColors.creamSurface;
    final primaryText = isDark ? Colors.white : AppColors.brownPrimary;
    final subText = primaryText.withValues(alpha: 0.78);
    final pillBg = isDark ? AppColors.brownPrimary : Colors.white;

    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.72,
        ),
        decoration: BoxDecoration(
          color: sheetBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 110,
              height: 4,
              decoration: BoxDecoration(
                color: primaryText,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 16),

            // Header Kategori + Badge Persentase
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.creamSurface
                          : AppColors.brownPrimary,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(
                      summary.category.icon,
                      color: isDark ? AppColors.brownPrimary : Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          summary.category.name,
                          style: TextStyle(
                            color: primaryText,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$periodLabel • ${summary.records.length} catatan',
                          style: TextStyle(
                            color: subText,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: summary.color,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${summary.percentage.round()}%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),
            Divider(
              height: 1,
              color: primaryText.withValues(alpha: 0.15),
            ),

            // Daftar Seluruh Catatan pada Kategori Tersebut
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
                itemCount: summary.records.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final item = summary.records[index];
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: pillBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                style: TextStyle(
                                  color: primaryText,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                Formatters.fullDate(item.createdAt),
                                style: TextStyle(
                                  color: subText,
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          Formatters.rupiah(item.amount),
                          style: TextStyle(
                            color: primaryText,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // Footer Total Penjumlahan Kategori
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
              decoration: BoxDecoration(
                color: isDark ? AppColors.brownPrimary : AppColors.brownPrimary,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total (${summary.records.length} item)',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    Formatters.rupiah(summary.totalAmount),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
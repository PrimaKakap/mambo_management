//lib/core/widgets/sheets/transaction_type_sheet.dart
import 'package:flutter/material.dart';
import '../../../../data/models/transaction_category.dart';
import '../../theme/app_colors.dart';

class TransactionTypeSheet extends StatefulWidget {
  final TransactionType initialType;
  final ValueChanged<TransactionCategoryItem>? onSelectCategory;

  const TransactionTypeSheet({
    super.key,
    required this.initialType,
    this.onSelectCategory,
  });

  static Future<void> show(
    BuildContext context, {
    required TransactionType type,
    ValueChanged<TransactionCategoryItem>? onSelectCategory,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (_) => TransactionTypeSheet(
        initialType: type,
        onSelectCategory: onSelectCategory,
      ),
    );
  }

  @override
  State<TransactionTypeSheet> createState() => _TransactionTypeSheetState();
}

class _TransactionTypeSheetState extends State<TransactionTypeSheet> {
  late TransactionType _currentType;

  @override
  void initState() {
    super.initState();
    _currentType = widget.initialType;
  }

  void _switchType() {
    setState(() {
      _currentType = _currentType == TransactionType.expense
          ? TransactionType.income
          : TransactionType.expense;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetBg = isDark ? AppColors.brownDarkBase : AppColors.creamSurface;
    final primaryTone = isDark ? AppColors.creamSurface : AppColors.brownPrimary;
    final iconColor = isDark ? AppColors.brownPrimary : Colors.white;

    final isExpense = _currentType == TransactionType.expense;
    final categories = isExpense
        ? TransactionCategoryItem.expenseCategories
        : TransactionCategoryItem.incomeCategories;

    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.62,
        ),
        decoration: BoxDecoration(
          color: sheetBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            // Handle Bar Atas
            Container(
              width: 130,
              height: 4,
              decoration: BoxDecoration(
                color: primaryTone,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 18),

            // Judul Header + Indikator Segitiga Merah / Hijau
            GestureDetector(
              onTap: _switchType,
              behavior: HitTestBehavior.opaque,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isExpense ? 'Tipe Pengeluaran' : 'Tipe Pemasukan',
                    style: TextStyle(
                      color: primaryTone,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _TriangleDirectionIcon(isExpense: isExpense),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Daftar Kategori
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(22, 4, 22, 24),
                itemCount: categories.length,
                separatorBuilder: (_, _) => const SizedBox(height: 14),
                itemBuilder: (context, index) {
                  final item = categories[index];
                  return InkWell(
                    onTap: () {
                      Navigator.pop(context);
                      widget.onSelectCategory?.call(item);
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: primaryTone,
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: Icon(
                            item.icon,
                            color: iconColor,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            item.name,
                            style: TextStyle(
                              color: primaryTone,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TriangleDirectionIcon extends StatelessWidget {
  final bool isExpense;

  const _TriangleDirectionIcon({required this.isExpense});

  @override
  Widget build(BuildContext context) {
    final color = isExpense ? const Color(0xFFE51C23) : const Color(0xFF4CD92B);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!isExpense) ...[
          Container(width: 14, height: 2.2, color: color),
          const SizedBox(height: 1.5),
        ],
        CustomPaint(
          size: const Size(14, 9),
          painter: _TrianglePainter(color: color, pointDown: isExpense),
        ),
        if (isExpense) ...[
          const SizedBox(height: 1.5),
          Container(width: 14, height: 2.2, color: color),
        ],
      ],
    );
  }
}

class _TrianglePainter extends CustomPainter {
  final Color color;
  final bool pointDown;

  _TrianglePainter({required this.color, required this.pointDown});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path();
    if (pointDown) {
      path.moveTo(0, 0);
      path.lineTo(size.width, 0);
      path.lineTo(size.width / 2, size.height);
    } else {
      path.moveTo(size.width / 2, 0);
      path.lineTo(size.width, size.height);
      path.lineTo(0, size.height);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _TrianglePainter oldDelegate) =>
      oldDelegate.pointDown != pointDown || oldDelegate.color != color;
}
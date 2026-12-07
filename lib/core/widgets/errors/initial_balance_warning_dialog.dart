//lib/core/errors/initial_balance_warning_dialog.dart
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

class InitialBalanceWarningDialog extends StatelessWidget {
  final VoidCallback onOpenSettings;

  const InitialBalanceWarningDialog({
    super.key,
    required this.onOpenSettings,
  });

  static Future<void> show(
    BuildContext context, {
    required VoidCallback onOpenSettings,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => InitialBalanceWarningDialog(
        onOpenSettings: onOpenSettings,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dialogBg = isDark ? AppColors.brownPrimary : AppColors.creamSurface;
    final textColor = isDark ? Colors.white : AppColors.brownPrimary;
    final accentBg = isDark ? AppColors.creamSurface : AppColors.brownPrimary;
    final accentFg = isDark ? AppColors.brownPrimary : Colors.white;

    return Dialog(
      backgroundColor: dialogBg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: accentBg,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.account_balance_wallet_outlined,
                color: accentFg,
                size: 24,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Saldo Awal Belum Diatur',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: textColor,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Atur saldo awal terlebih dahulu di menu Pengaturan agar nilai Uang Tersisa dapat menjadi patokan keuanganmu setiap hari.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: textColor.withValues(alpha: 0.85),
                fontSize: 12.5,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: textColor,
                      side: BorderSide(color: textColor, width: 1.2),
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Nanti',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      onOpenSettings();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentBg,
                      foregroundColor: accentFg,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Atur Sekarang',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
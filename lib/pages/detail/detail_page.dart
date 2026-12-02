//lib/pages/detail/detail_page.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/navigation/mambo_bottom_navbar.dart';
import '../../data/models/transaction_record.dart';
import 'bloc/detail_bloc.dart';
import 'bloc/detail_event.dart';
import 'bloc/detail_state.dart';

class DetailPage extends StatelessWidget {
  const DetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DetailBloc()..add(LoadTodayDetail()),
      child: const _DetailView(),
    );
  }
}

class _DetailView extends StatelessWidget {
  const _DetailView();

  void _backToHome(BuildContext context) {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const headerBg = AppColors.brownPrimary;
    final cardBg = isDark ? AppColors.brownPrimary : AppColors.creamSurface;
    final primaryText = isDark ? Colors.white : AppColors.brownPrimary;
    final subText = primaryText.withValues(alpha: 0.8);
    final innerPillBg =
        isDark ? AppColors.brownDarkBase : AppColors.brownPrimary;
    final iconBoxBg = isDark ? AppColors.creamSurface : AppColors.brownPrimary;
    final iconColor = isDark ? AppColors.brownPrimary : Colors.white;
    final navBarBg = isDark ? const Color(0xFF26170D) : AppColors.brownDarkBase;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: headerBg,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: navBarBg,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onHorizontalDragEnd: (details) {
          // Swipe dari kiri ke kanan layar -> kembali ke Homepage
          if ((details.primaryVelocity ?? 0) > 400) {
            _backToHome(context);
          }
        },
        child: Scaffold(
          appBar: PreferredSize(
            preferredSize: const Size.fromHeight(56),
            child: Container(
              color: headerBg,
              child: SafeArea(
                bottom: false,
                child: SizedBox(
                  height: 56,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: IconButton(
                          onPressed: () => _backToHome(context),
                          icon: Transform.scale(
                            scaleX: -1,
                            child: const Icon(
                              Icons.play_arrow,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                      const Text(
                        'Detail',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          body: BlocBuilder<DetailBloc, DetailState>(
            builder: (context, state) {
              if (state.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              final incomeMore = state.totalPemasukan > state.totalPengeluaran;
              final expenseMore = state.totalPengeluaran > state.totalPemasukan;

              final incomeDisplay = incomeMore
                  ? '+ ${Formatters.rupiah(state.totalPemasukan)}'
                  : Formatters.rupiah(state.totalPemasukan);

              final expenseDisplay = expenseMore
                  ? '- ${Formatters.rupiah(state.totalPengeluaran)}'
                  : Formatters.rupiah(state.totalPengeluaran);

              final incomeColor =
                  incomeMore ? const Color(0xFF66E334) : Colors.white;
              final expenseColor =
                  expenseMore ? const Color(0xFFFF5252) : Colors.white;

              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 22),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    children: [
                      Text(
                        Formatters.fullDate(state.today),
                        style: TextStyle(
                          color: primaryText,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: innerPillBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            _buildSummaryColumn(
                              label: 'Pemasukan',
                              value: incomeDisplay,
                              valueColor: incomeColor,
                            ),
                            _buildSummaryColumn(
                              label: 'Pengeluaran',
                              value: expenseDisplay,
                              valueColor: expenseColor,
                            ),
                            _buildSummaryColumn(
                              label: 'Selisih',
                              value: Formatters.rupiah(state.selisih),
                              valueColor: Colors.white,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      if (state.records.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 28),
                          child: Text(
                            'Belum ada catatan pemasukan atau pengeluaran hari ini.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: subText,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: state.records.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 16),
                          itemBuilder: (context, index) {
                            return _buildTransactionRow(
                              record: state.records[index],
                              iconBoxBg: iconBoxBg,
                              iconColor: iconColor,
                              titleColor: primaryText,
                              subColor: subText,
                            );
                          },
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
          bottomNavigationBar: MamboBottomNavbar(
            currentIndex: 2,
            onTap: (index) {
              if (index == 1) {
                _backToHome(context);
              } else if (index == 0) {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Halaman Rekap akan dibuat pada tahap berikutnya.',
                      ),
                      duration: Duration(seconds: 2),
                    ),
                  );
              }
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryColumn({
    required String label,
    required String value,
    required Color valueColor,
  }) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                color: valueColor,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionRow({
    required TransactionRecord record,
    required Color iconBoxBg,
    required Color iconColor,
    required Color titleColor,
    required Color subColor,
  }) {
    final category = record.category;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: iconBoxBg,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(category.icon, color: iconColor, size: 22),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                category.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: titleColor,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                record.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: subColor,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Text(
          Formatters.rupiah(record.amount),
          style: TextStyle(
            color: titleColor,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
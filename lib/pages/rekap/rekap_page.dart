//lib/pages/rekap/rekap_page.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/charts/rekap_donut_chart.dart';
import '../../core/widgets/sheets/category_history_sheet.dart';
import '../../data/models/transaction_category.dart';
import 'bloc/rekap_bloc.dart';
import 'bloc/rekap_event.dart';
import 'bloc/rekap_state.dart';

class RekapPage extends StatefulWidget {
  const RekapPage({super.key});

  @override
  State<RekapPage> createState() => _RekapPageState();
}

class _RekapPageState extends State<RekapPage> {
  DateTime? _tempStart;
  DateTime? _tempEnd;
  late DateTime _displayedMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _displayedMonth = DateTime(now.year, now.month);
    _tempStart = DateTime(now.year, now.month, now.day).subtract(
      const Duration(days: 6),
    );
    _tempEnd = DateTime(now.year, now.month, now.day);
  }

  String _formatPeriodLabel(RekapState state) {
    const months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];

    if (state.period == RekapPeriod.bulan) {
      return '${months[state.startDate.month - 1]} ${state.startDate.year}';
    }
    if (state.period == RekapPeriod.tahun) {
      return 'Tahun ${state.startDate.year}';
    }

    final s = state.startDate;
    final e = state.endDate;
    if (s.year == e.year && s.month == e.month) {
      return '${s.day} - ${e.day} ${months[e.month - 1]} ${e.year}';
    }
    if (s.year == e.year) {
      return '${s.day} ${months[s.month - 1]} - ${e.day} ${months[e.month - 1]} ${e.year}';
    }
    return '${s.day}/${s.month}/${s.year} - ${e.day}/${e.month}/${e.year}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final topPadding = (screenHeight * 0.018).clamp(12.0, 20.0);

    final headerBg = isDark ? AppColors.creamSurface : AppColors.brownPrimary;
    final headerFg = isDark ? AppColors.brownPrimary : Colors.white;
    final cardBg = isDark ? AppColors.brownPrimary : AppColors.creamSurface;
    final primaryText = isDark ? Colors.white : AppColors.brownPrimary;
    final activePillBg = isDark ? AppColors.creamSurface : AppColors.brownPrimary;
    final activePillFg = isDark ? AppColors.brownPrimary : Colors.white;
    final navBarBg = isDark ? const Color(0xFF26170D) : AppColors.brownDarkBase;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        systemNavigationBarColor: navBarBg,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: BlocBuilder<RekapBloc, RekapState>(
            builder: (context, state) {
              if (state.isLoading && state.summaries.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              final bloc = context.read<RekapBloc>();
              final periodLabel = _formatPeriodLabel(state);

              return SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(16, topPadding, 16, 28),
                child: Column(
                  children: [
                    // Floating Header Rekap
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: headerBg,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Center(
                        child: Text(
                          'Rekap',
                          style: TextStyle(
                            color: headerFg,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Card Atas: Filter Periode + Calendar Picker / Donut Chart
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(14, 16, 14, 22),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        children: [
                          // Segmented Tab (Sekarang | Bulan | Tahun | Custom)
                          _buildPeriodTabBar(
                            currentPeriod: state.period,
                            borderColor: primaryText,
                            activeBg: activePillBg,
                            activeFg: activePillFg,
                            inactiveFg: primaryText,
                            onSelect: (p) {
                              if (p == RekapPeriod.custom) {
                                _tempStart = state.startDate;
                                _tempEnd = state.endDate;
                                _displayedMonth = DateTime(
                                  state.endDate.year,
                                  state.endDate.month,
                                );
                              }
                              bloc.add(ChangeRekapPeriod(p));
                            },
                          ),
                          const SizedBox(height: 16),

                          if (state.showCustomCalendar)
                            _buildInlineCalendarPicker(
                              primaryText: primaryText,
                              activeBg: activePillBg,
                              activeFg: activePillFg,
                              isDark: isDark,
                              onApply: (start, end) {
                                bloc.add(
                                  ApplyCustomDateRange(
                                    startDate: start,
                                    endDate: end,
                                  ),
                                );
                              },
                            )
                          else ...[
                            // Rentang Tanggal Aktif (tap untuk buka ulang kalender jika Custom)
                            GestureDetector(
                              onTap: state.period == RekapPeriod.custom
                                  ? () => bloc.add(
                                        const ToggleCustomCalendarPicker(true),
                                      )
                                  : null,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    periodLabel,
                                    style: TextStyle(
                                      color: primaryText,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  if (state.period == RekapPeriod.custom) ...[
                                    const SizedBox(width: 6),
                                    Icon(
                                      Icons.calendar_month_rounded,
                                      size: 16,
                                      color: primaryText,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Toggle Pengeluaran | Pemasukan
                            _buildTypeToggle(
                              selectedType: state.selectedType,
                              borderColor: primaryText,
                              activeBg: activePillBg,
                              activeFg: activePillFg,
                              inactiveFg: primaryText,
                              onSelect: (t) => bloc.add(ChangeRekapType(t)),
                            ),
                            const SizedBox(height: 22),

                            // Donut Chart Persentase
                            RekapDonutChart(
                              summaries: state.summaries,
                              size: 195,
                              emptyRingColor: primaryText.withValues(alpha: 0.14),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Card Bawah: Daftar Persentase & Total per Kategori (Klik untuk Rincian)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: state.summaries.isEmpty
                          ? Padding(
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              child: Text(
                                state.selectedType == TransactionType.expense
                                    ? 'Belum ada data pengeluaran pada rentang ini.'
                                    : 'Belum ada data pemasukan pada rentang ini.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: primaryText.withValues(alpha: 0.75),
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            )
                          : ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: state.summaries.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final item = state.summaries[index];
                                return InkWell(
                                  onTap: () => CategoryHistorySheet.show(
                                    context,
                                    summary: item,
                                    periodLabel: periodLabel,
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 3,
                                    ),
                                    child: Row(
                                      children: [
                                        // Badge Persentase Berwarna
                                        Container(
                                          width: 54,
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: item.color,
                                            borderRadius:
                                                BorderRadius.circular(7),
                                          ),
                                          child: Center(
                                            child: Text(
                                              '${item.percentage.round()}%',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),

                                        // Nama Kategori
                                        Expanded(
                                          child: Text(
                                            item.category.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: primaryText,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),

                                        // Total Nominal Kategori
                                        Text(
                                          Formatters.rupiah(item.totalAmount),
                                          style: TextStyle(
                                            color: primaryText,
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildPeriodTabBar({
    required RekapPeriod currentPeriod,
    required Color borderColor,
    required Color activeBg,
    required Color activeFg,
    required Color inactiveFg,
    required ValueChanged<RekapPeriod> onSelect,
  }) {
    const items = [
      (period: RekapPeriod.sekarang, label: 'Sekarang'),
      (period: RekapPeriod.bulan, label: 'Bulan'),
      (period: RekapPeriod.tahun, label: 'Tahun'),
      (period: RekapPeriod.custom, label: 'Custom'),
    ];

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 1.3),
      ),
      child: Row(
        children: items.map((item) {
          final isActive = currentPeriod == item.period;
          return Expanded(
            child: GestureDetector(
              onTap: () => onSelect(item.period),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isActive ? activeBg : Colors.transparent,
                  borderRadius: BorderRadius.circular(10.5),
                ),
                child: Center(
                  child: Text(
                    item.label,
                    style: TextStyle(
                      color: isActive ? activeFg : inactiveFg,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTypeToggle({
    required TransactionType selectedType,
    required Color borderColor,
    required Color activeBg,
    required Color activeFg,
    required Color inactiveFg,
    required ValueChanged<TransactionType> onSelect,
  }) {
    final isExpense = selectedType == TransactionType.expense;

    return Container(
      width: 215,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor, width: 1.3),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => onSelect(TransactionType.expense),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 7),
                decoration: BoxDecoration(
                  color: isExpense ? activeBg : Colors.transparent,
                  borderRadius: BorderRadius.circular(8.5),
                ),
                child: Center(
                  child: Text(
                    'Pengeluaran',
                    style: TextStyle(
                      color: isExpense ? activeFg : inactiveFg,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => onSelect(TransactionType.income),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 7),
                decoration: BoxDecoration(
                  color: !isExpense ? activeBg : Colors.transparent,
                  borderRadius: BorderRadius.circular(8.5),
                ),
                child: Center(
                  child: Text(
                    'Pemasukan',
                    style: TextStyle(
                      color: !isExpense ? activeFg : inactiveFg,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Inline Calendar Range Picker untuk opsi Custom
  Widget _buildInlineCalendarPicker({
    required Color primaryText,
    required Color activeBg,
    required Color activeFg,
    required bool isDark,
    required void Function(DateTime start, DateTime end) onApply,
  }) {
    const months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    const weekDays = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

    final firstDayOfMonth = DateTime(
      _displayedMonth.year,
      _displayedMonth.month,
      1,
    );
    final daysInMonth = DateTime(
      _displayedMonth.year,
      _displayedMonth.month + 1,
      0,
    ).day;
    final leadingBlanks = firstDayOfMonth.weekday - 1;

    final surfaceBox = isDark
        ? AppColors.brownDarkBase.withValues(alpha: 0.7)
        : Colors.white.withValues(alpha: 0.85);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
      decoration: BoxDecoration(
        color: surfaceBox,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: primaryText.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          // Navigasi Bulan & Tahun Kalender
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () {
                  setState(() {
                    _displayedMonth = DateTime(
                      _displayedMonth.year,
                      _displayedMonth.month - 1,
                    );
                  });
                },
                icon: Icon(Icons.chevron_left_rounded, color: primaryText),
                visualDensity: VisualDensity.compact,
              ),
              Text(
                '${months[_displayedMonth.month - 1]} ${_displayedMonth.year}',
                style: TextStyle(
                  color: primaryText,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              IconButton(
                onPressed: () {
                  setState(() {
                    _displayedMonth = DateTime(
                      _displayedMonth.year,
                      _displayedMonth.month + 1,
                    );
                  });
                },
                icon: Icon(Icons.chevron_right_rounded, color: primaryText),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 6),

          // Header Nama Hari
          Row(
            children: weekDays
                .map(
                  (d) => Expanded(
                    child: Center(
                      child: Text(
                        d,
                        style: TextStyle(
                          color: primaryText.withValues(alpha: 0.7),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 6),

          // Grid Tanggal
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: leadingBlanks + daysInMonth,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 4,
              crossAxisSpacing: 2,
              childAspectRatio: 1.15,
            ),
            itemBuilder: (context, index) {
              if (index < leadingBlanks) return const SizedBox.shrink();
              final day = index - leadingBlanks + 1;
              final date = DateTime(
                _displayedMonth.year,
                _displayedMonth.month,
                day,
              );

              final isStart = _tempStart != null && _isSameDay(date, _tempStart!);
              final isEnd = _tempEnd != null && _isSameDay(date, _tempEnd!);
              final isInRange = _tempStart != null &&
                  _tempEnd != null &&
                  date.isAfter(_tempStart!) &&
                  date.isBefore(_tempEnd!);

              return GestureDetector(
                onTap: () {
                  setState(() {
                    if (_tempStart == null ||
                        (_tempStart != null && _tempEnd != null)) {
                      _tempStart = date;
                      _tempEnd = null;
                    } else if (date.isBefore(_tempStart!)) {
                      _tempEnd = _tempStart;
                      _tempStart = date;
                    } else {
                      _tempEnd = date;
                    }
                  });
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: (isStart || isEnd)
                        ? activeBg
                        : isInRange
                            ? activeBg.withValues(alpha: 0.22)
                            : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      '$day',
                      style: TextStyle(
                        color: (isStart || isEnd) ? activeFg : primaryText,
                        fontSize: 12,
                        fontWeight: (isStart || isEnd)
                            ? FontWeight.w800
                            : FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),

          // Info Rentang Pilihan & Tombol Terapkan
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  _tempStart == null
                      ? 'Pilih tanggal mulai'
                      : _tempEnd == null
                          ? 'Mulai: ${_tempStart!.day}/${_tempStart!.month}/${_tempStart!.year} (pilih akhir)'
                          : '${_tempStart!.day}/${_tempStart!.month}/${_tempStart!.year} - ${_tempEnd!.day}/${_tempEnd!.month}/${_tempEnd!.year}',
                  style: TextStyle(
                    color: primaryText.withValues(alpha: 0.8),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: _tempStart == null
                    ? null
                    : () => onApply(_tempStart!, _tempEnd ?? _tempStart!),
                style: ElevatedButton.styleFrom(
                  backgroundColor: activeBg,
                  foregroundColor: activeFg,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Terapkan',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
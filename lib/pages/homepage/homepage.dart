//lib/pages/homepage.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/widgets/buttons/primary_action_button.dart';
import '../../core/widgets/cards/header_card.dart';
import '../../core/widgets/cards/summary_card.dart';
import '../../core/widgets/character/mambo_stage.dart';
import '../../core/widgets/sheets/transaction_type_sheet.dart';
import '../../data/models/transaction_category.dart';
import '../../providers/audio_provider.dart';
import '../../providers/theme_provider.dart';
import '../record_transaction/bloc/record_transaction_state.dart';
import '../record_transaction/record_transaction.dart';
import 'bloc/homepage_bloc.dart';
import 'bloc/homepage_event.dart';
import 'bloc/homepage_state.dart';

class Homepage extends StatefulWidget {
  final VoidCallback onNavigateToDetail;
  final VoidCallback onNavigateToRekap;

  const Homepage({
    super.key,
    required this.onNavigateToDetail,
    required this.onNavigateToRekap,
  });

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  Offset? _dragStartPosition;

  void _openCategorySheet(TransactionType type) {
    TransactionTypeSheet.show(
      context,
      type: type,
      onSelectCategory: (selectedCategory) async {
        final result = await Navigator.push<RecordedBatchResult>(
          context,
          MaterialPageRoute(
            builder: (_) => RecordTransactionPage(category: selectedCategory),
          ),
        );

        if (result != null && mounted) {
          context.read<HomepageBloc>().add(
                RecordBatchTransaction(
                  categoryId: result.category.id,
                  isExpense: result.category.type == TransactionType.expense,
                  items: result.items,
                ),
              );

          // Berpindah halus ke halaman Detail setelah mencatat transaksi
          widget.onNavigateToDetail();
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);
    final screenHeight = screenSize.height;
    final screenWidth = screenSize.width;
    final topPadding = (screenHeight * 0.018).clamp(12.0, 20.0);
    final audioProvider = context.watch<AudioProvider>();

    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onVerticalDragStart: (details) {
          _dragStartPosition = details.globalPosition;
        },
        onVerticalDragEnd: (details) {
          final startPos = _dragStartPosition;
          _dragStartPosition = null;
          if (startPos == null) return;

          final startedInBottomHalf = startPos.dy > screenHeight * 0.55;
          final isSwipeUp = (details.primaryVelocity ?? 0) < -350;

          if (startedInBottomHalf && isSwipeUp) {
            final isLeftSide = startPos.dx < (screenWidth / 2);
            _openCategorySheet(
              isLeftSide ? TransactionType.income : TransactionType.expense,
            );
          }
        },
        child: SafeArea(
          bottom: false,
          child: BlocBuilder<HomepageBloc, HomepageState>(
            builder: (context, state) {
              return Column(
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(16, topPadding, 16, 0),
                    child: Column(
                      children: [
                        HeaderCard(
                          songTitle: audioProvider.trackTitle,
                          isPlaying: audioProvider.isPlaying,
                        ),
                        const SizedBox(height: 12),
                        SummaryCard(
                          selectedDate: state.selectedDate,
                          pemasukan: state.pemasukan,
                          uangTersisa: state.uangTersisa,
                          pengeluaran: state.pengeluaran,
                          onPrevDate: () => context
                              .read<HomepageBloc>()
                              .add(const ChangeSelectedDate(-1)),
                          onNextDate: () => context
                              .read<HomepageBloc>()
                              .add(const ChangeSelectedDate(1)),
                          onTapRekap: widget.onNavigateToRekap,
                          onTapDetail: widget.onNavigateToDetail,
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: PrimaryActionButton(
                                label: 'Catat pemasukan',
                                onTap: () => _openCategorySheet(
                                  TransactionType.income,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: PrimaryActionButton(
                                label: 'Catat pengeluaran',
                                onTap: () => _openCategorySheet(
                                  TransactionType.expense,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: MamboStage(
                      characterAsset: state.characterAsset,
                      isAudioPlaying: audioProvider.isPlaying,
                      isSfxMuted: audioProvider.isSfxMuted,
                      onToggleSfxMute: () =>
                          context.read<AudioProvider>().toggleSfxMute(),
                      onToggleAudio: () =>
                          context.read<AudioProvider>().toggleBgm(),
                      onToggleTheme: () =>
                          context.read<ThemeProvider>().toggleTheme(),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
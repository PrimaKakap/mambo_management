// lib/pages/homepage/homepage.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/widgets/errors/initial_balance_warning_dialog.dart';
import '../../core/widgets/buttons/primary_action_button.dart';
import '../../core/widgets/cards/header_card.dart';
import '../../core/widgets/cards/summary_card.dart';
import '../../core/widgets/character/mambo_stage.dart';
import '../../core/widgets/settings/settings_card.dart';
import '../../core/widgets/sheets/transaction_type_sheet.dart';
import '../../data/database/database_helper.dart';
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
  final ValueChanged<bool>? onSettingsVisibilityChanged;

  const Homepage({
    super.key,
    required this.onNavigateToDetail,
    required this.onNavigateToRekap,
    this.onSettingsVisibilityChanged,
  });

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  Offset? _dragStartPosition;
  bool _isSettingsOpen = false;

  void _setSettingsOpen(bool isOpen) {
    setState(() => _isSettingsOpen = isOpen);
    widget.onSettingsVisibilityChanged?.call(isOpen);
  }

  void _openCategorySheet(TransactionType type) {
    if (_isSettingsOpen) return;

    final hasSetBalance =
        context.read<HomepageBloc>().state.hasSetInitialBalance;

    if (!hasSetBalance) {
      InitialBalanceWarningDialog.show(
        context,
        onOpenSettings: () {
          if (!mounted) return;
          _setSettingsOpen(true);
        },
      );
      return;
    }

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

          widget.onNavigateToDetail();
        }
      },
    );
  }

  Widget _buildMainCards(
    BuildContext context,
    HomepageState state,
    AudioProvider audioProvider,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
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
                onTap: () => _openCategorySheet(TransactionType.income),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: PrimaryActionButton(
                label: 'Catat pengeluaran',
                onTap: () => _openCategorySheet(TransactionType.expense),
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);
    final screenHeight = screenSize.height;
    final screenWidth = screenSize.width;
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    final topPadding = isLandscape
        ? 8.0
        : (screenHeight * 0.018).clamp(12.0, 20.0);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final audioProvider = context.watch<AudioProvider>();

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onVerticalDragStart: (details) {
          if (_isSettingsOpen) return;
          _dragStartPosition = details.globalPosition;
        },
        onVerticalDragEnd: (details) {
          final startPos = _dragStartPosition;
          _dragStartPosition = null;
          if (startPos == null || _isSettingsOpen) return;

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
              return Stack(
                children: [
                  // Layer Utama Homepage (dinonaktifkan saat Pengaturan terbuka)
                  IgnorePointer(
                    ignoring: _isSettingsOpen,
                    child: isLandscape
                        ? Row(
                            children: [
                              // Kiri: Kartu & Tombol (scrollable agar bebas overflow)
                              Expanded(
                                flex: 5,
                                child: SingleChildScrollView(
                                  padding: EdgeInsets.fromLTRB(
                                    16,
                                    topPadding,
                                    8,
                                    12,
                                  ),
                                  child: _buildMainCards(
                                    context,
                                    state,
                                    audioProvider,
                                  ),
                                ),
                              ),
                              // Kanan: Panggung Mambo (3 tombol kontrol)
                              Expanded(
                                flex: 5,
                                child: MamboStage(
                                  characterAsset: state.characterAsset,
                                  isAudioPlaying: audioProvider.isPlaying,
                                  isSfxMuted: audioProvider.isSfxMuted,
                                  onToggleSfxMute: () => context
                                      .read<AudioProvider>()
                                      .toggleSfxMute(),
                                  onToggleAudio: () =>
                                      context.read<AudioProvider>().toggleBgm(),
                                  onOpenSettings: () => _setSettingsOpen(true),
                                ),
                              ),
                            ],
                          )
                        : Column(
                            children: [
                              Padding(
                                padding: EdgeInsets.fromLTRB(
                                  16,
                                  topPadding,
                                  16,
                                  0,
                                ),
                                child: _buildMainCards(
                                  context,
                                  state,
                                  audioProvider,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Expanded(
                                child: MamboStage(
                                  characterAsset: state.characterAsset,
                                  isAudioPlaying: audioProvider.isPlaying,
                                  isSfxMuted: audioProvider.isSfxMuted,
                                  onToggleSfxMute: () => context
                                      .read<AudioProvider>()
                                      .toggleSfxMute(),
                                  onToggleAudio: () =>
                                      context.read<AudioProvider>().toggleBgm(),
                                  onOpenSettings: () => _setSettingsOpen(true),
                                ),
                              ),
                            ],
                          ),
                  ),

                  // Overlay Card Pengaturan (Ukuran Card Tetap & Scrollable di Dalam)
                  if (_isSettingsOpen)
                    Positioned.fill(
                      child: GestureDetector(
                        // Tap di luar kartu membatalkan perubahan
                        onTap: () => _setSettingsOpen(false),
                        child: Container(
                          color: Colors.black.withValues(alpha: 0.42),
                          padding: EdgeInsets.fromLTRB(
                            isLandscape ? 48 : 16,
                            isLandscape ? 12 : topPadding + 86,
                            isLandscape ? 48 : 16,
                            bottomInset > 0 ? bottomInset + 8 : 12,
                          ),
                          child: GestureDetector(
                            onTap: () {},
                            child: SettingsCard(
                              initialBalance: state.initialBalance,
                              hasSetInitialBalance: state.hasSetInitialBalance,
                              sfxVolume: audioProvider.sfxVolume,
                              bgmVolume: audioProvider.bgmVolume,
                              useCustomBgm: audioProvider.useCustomBgm,
                              customBgmName: audioProvider.customBgmName,
                              hasSavedCustomBgm: audioProvider.hasCustomBgm,
                              isDarkMode: Theme.of(context).brightness ==
                                  Brightness.dark,
                              onSave: ({
                                required initialBalance,
                                required sfxVolume,
                                required bgmVolume,
                                required useCustomBgm,
                                stagedNewFilePath,
                                stagedNewFileName,
                                required isDarkMode,
                                required shouldResetAllData,
                              }) async {
                                final homepageBloc =
                                    context.read<HomepageBloc>();
                                final audio = context.read<AudioProvider>();
                                final theme = context.read<ThemeProvider>();

                                if (shouldResetAllData) {
                                  // Reset seluruh data pencatatan & kembalikan pengaturan ke default
                                  await DatabaseHelper.instance.resetAllData();
                                  await audio.resetToDefaultAudio();
                                  await theme.setDarkMode(false);
                                  homepageBloc.add(LoadHomepageData());
                                } else {
                                  if (initialBalance != null) {
                                    homepageBloc.add(
                                      UpdateInitialBalance(initialBalance),
                                    );
                                  }

                                  await audio.saveAudioSettings(
                                    sfxVolume: sfxVolume,
                                    bgmVolume: bgmVolume,
                                    useCustomBgm: useCustomBgm,
                                    stagedNewFilePath: stagedNewFilePath,
                                    stagedNewFileName: stagedNewFileName,
                                  );

                                  await theme.setDarkMode(isDarkMode);
                                }

                                if (mounted) {
                                  _setSettingsOpen(false);
                                }
                              },
                              onClose: () => _setSettingsOpen(false),
                            ),
                          ),
                        ),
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
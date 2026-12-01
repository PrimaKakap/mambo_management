//lib/pages/homepage.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../core/widgets/buttons/primary_action_button.dart';
import '../core/widgets/cards/header_card.dart';
import '../core/widgets/cards/summary_card.dart';
import '../core/widgets/character/mambo_stage.dart';
import '../providers/audio_provider.dart';
import '../providers/theme_provider.dart';
import 'bloc/homepage_bloc.dart';
import 'bloc/homepage_event.dart';
import 'bloc/homepage_state.dart';

class Homepage extends StatelessWidget {
  const Homepage({super.key});

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final topPadding = (screenHeight * 0.018).clamp(12.0, 20.0);
    final audioProvider = context.watch<AudioProvider>();

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<HomepageBloc, HomepageState>(
          builder: (context, state) {
            return Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(16, topPadding, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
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
                      ),
                      const SizedBox(height: 14),
                      const PrimaryActionButton(label: 'Catat pengeluaran'),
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
    );
  }
}
//lib/core/widgets/character/mambo_stage.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_colors.dart';
import '../navigation/mambo_bottom_navbar.dart';
import 'mambo_character.dart';
import 'speaker_indicator.dart';

class MamboStage extends StatelessWidget {
  final String characterAsset;
  final bool isAudioPlaying;
  final bool isSfxMuted;
  final VoidCallback onToggleTheme;
  final VoidCallback onToggleAudio;
  final VoidCallback onToggleSfxMute;
  final ValueChanged<int> onNavTap;

  const MamboStage({
    super.key,
    required this.characterAsset,
    required this.isAudioPlaying,
    required this.isSfxMuted,
    required this.onToggleTheme,
    required this.onToggleAudio,
    required this.onToggleSfxMute,
    required this.onNavTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    final archColor = isDark ? AppColors.darkArch : AppColors.lightArch;
    final bottomStripColor =
        isDark ? const Color(0xFF26170D) : AppColors.brownDarkBase;
    final circleBtnBg = isDark ? AppColors.creamSurface : AppColors.brownPrimary;
    final circleBtnIcon = isDark ? AppColors.brownPrimary : Colors.white;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        systemNavigationBarColor: bottomStripColor,
        systemNavigationBarIconBrightness: Brightness.light,
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final stageW = constraints.maxWidth;
          final stageH = constraints.maxHeight;

          // Tinggi area navbar (68px + safe area bawah HP)
          final bottomBarH = 68.0 + bottomInset;
          final availableStageH = (stageH - bottomBarH).clamp(180.0, 600.0);

          final visualTableH = stageW * 0.26;
          final archW = (stageW * 0.78).clamp(240.0, 340.0);
          final archH = (availableStageH * 0.64).clamp(170.0, 255.0);
          final mamboSize = (availableStageH * 0.72).clamp(190.0, 275.0);
          final speakerSize = (stageW * 0.27).clamp(88.0, 118.0);
          final btnSize = (stageW * 0.135).clamp(46.0, 56.0);

          return Stack(
            alignment: Alignment.bottomCenter,
            clipBehavior: Clip.none,
            children: [
              // 1. Lengkungan Backdrop
              Positioned(
                bottom: bottomBarH + (visualTableH * 0.45),
                child: Container(
                  width: archW,
                  height: archH,
                  decoration: BoxDecoration(
                    color: archColor,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(archW / 2),
                    ),
                  ),
                ),
              ),

              // 2. Strip Dasar Cokelat Tua
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: bottomBarH,
                child: Container(color: bottomStripColor),
              ),

              // 3. Meja Kayu
              Positioned(
                left: 0,
                right: 0,
                bottom: bottomBarH - (stageW * 0.21),
                height: stageW,
                child: Image.asset(
                  'assets/character/meja.png',
                  width: stageW,
                  height: stageW,
                  fit: BoxFit.fitWidth,
                ),
              ),

              // 4. Karakter Mambo (tengah meja)
              Positioned(
                bottom: bottomBarH + (visualTableH * 0.58),
                child: MamboCharacter(
                  defaultAsset: characterAsset,
                  happyAsset: 'assets/character/mambo_happy.png',
                  silentDefaultAsset: 'assets/character/mambo_silent.png',
                  silentHappyAsset: 'assets/character/mambo_happy_silent.png',
                  isMuted: isSfxMuted,
                  size: mamboSize,
                ),
              ),

              // 5. Speaker Indikator Backsound di Sisi Kanan Meja
              Positioned(
                right: 12,
                bottom: bottomBarH + (visualTableH * 0.42),
                child: SpeakerIndicator(
                  assetPath: 'assets/character/speaker.png',
                  size: speakerSize,
                  isPlaying: isAudioPlaying,
                ),
              ),

              // 6. Tiga Tombol Kontrol di Sisi Kiri (Volume SFX, BGM, Tema)
              Positioned(
                left: 16,
                bottom: bottomBarH + (visualTableH * 0.78),
                child: Column(
                  children: [
                    _CircleControlButton(
                      icon: isSfxMuted ? Icons.volume_off : Icons.volume_up,
                      size: btnSize,
                      bgColor: circleBtnBg,
                      iconColor: circleBtnIcon,
                      onTap: onToggleSfxMute,
                    ),
                    const SizedBox(height: 10),
                    _CircleControlButton(
                      icon: isAudioPlaying ? Icons.music_note : Icons.music_off,
                      size: btnSize,
                      bgColor: circleBtnBg,
                      iconColor: circleBtnIcon,
                      onTap: onToggleAudio,
                    ),
                    const SizedBox(height: 10),
                    _CircleControlButton(
                      icon: isDark ? Icons.dark_mode : Icons.wb_sunny,
                      size: btnSize,
                      bgColor: circleBtnBg,
                      iconColor: circleBtnIcon,
                      onTap: onToggleTheme,
                    ),
                  ],
                ),
              ),

              // 7. Navigation Bar Bawah (Home aktif: index 1)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: MamboBottomNavbar(
                  currentIndex: 1,
                  onTap: onNavTap,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CircleControlButton extends StatelessWidget {
  final IconData icon;
  final double size;
  final Color bgColor;
  final Color iconColor;
  final VoidCallback onTap;

  const _CircleControlButton({
    required this.icon,
    required this.size,
    required this.bgColor,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bgColor,
      shape: const CircleBorder(),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, color: iconColor, size: size * 0.52),
        ),
      ),
    );
  }
}
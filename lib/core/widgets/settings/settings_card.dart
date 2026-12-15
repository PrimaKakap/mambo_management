//lib/core/widgets/settings/settings_card.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../theme/app_colors.dart';
import '../../utils/formatters.dart';

class SettingsCard extends StatefulWidget {
  final double initialBalance;
  final bool hasSetInitialBalance;
  final double sfxVolume;
  final double bgmVolume;
  final bool isDarkMode;
  final void Function({
    required double? initialBalance,
    required double sfxVolume,
    required double bgmVolume,
    required bool isDarkMode,
  }) onSave;
  final VoidCallback onClose;

  const SettingsCard({
    super.key,
    required this.initialBalance,
    required this.hasSetInitialBalance,
    required this.sfxVolume,
    required this.bgmVolume,
    required this.isDarkMode,
    required this.onSave,
    required this.onClose,
  });

  @override
  State<SettingsCard> createState() => _SettingsCardState();
}

class _SettingsCardState extends State<SettingsCard> {
  late final TextEditingController _balanceController;
  final NumberFormat _formatter = NumberFormat.decimalPattern('id_ID');

  bool _isBalanceHidden = true;
  late double _draftSfxVolume;
  late double _draftBgmVolume;
  late bool _draftIsDark;

  @override
  void initState() {
    super.initState();
    final initialText = widget.hasSetInitialBalance
        ? _formatter.format(widget.initialBalance.round())
        : '';
    _balanceController = TextEditingController(text: initialText);
    _draftSfxVolume = widget.sfxVolume;
    _draftBgmVolume = widget.bgmVolume;
    _draftIsDark = widget.isDarkMode;
  }

  @override
  void dispose() {
    _balanceController.dispose();
    super.dispose();
  }

  void _handleSave() {
    final raw = _balanceController.text.replaceAll('.', '').trim();
    double? parsedBalance;

    if (raw.isNotEmpty) {
      parsedBalance = double.tryParse(raw) ?? 0.0;
    } else if (widget.hasSetInitialBalance) {
      parsedBalance = 0.0;
    }

    FocusScope.of(context).unfocus();
    widget.onSave(
      initialBalance: parsedBalance,
      sfxVolume: _draftSfxVolume,
      bgmVolume: _draftBgmVolume,
      isDarkMode: _draftIsDark,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final headerBg = isDark ? AppColors.creamSurface : AppColors.brownPrimary;
    final headerFg = isDark ? AppColors.brownPrimary : Colors.white;
    final bodyBg = isDark ? AppColors.brownPrimary : AppColors.creamSurface;
    final textColor = isDark ? Colors.white : AppColors.brownPrimary;
    final fieldBg = isDark ? AppColors.brownDarkBase : Colors.white;
    final borderColor = isDark ? AppColors.creamSurface : AppColors.brownPrimary;

    final previewBalanceText = _isBalanceHidden
        ? 'Rp. •••••••'
        : Formatters.rupiah(widget.initialBalance);

    return SafeArea(
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: bodyBg,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.16),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header Card Pengaturan
              Container(
                width: double.infinity,
                color: headerBg,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Text(
                      'Pengaturan',
                      style: TextStyle(
                        color: headerFg,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        // Tutup tanpa menyimpan (membatalkan perubahan)
                        onTap: widget.onClose,
                        child: Icon(
                          Icons.close_rounded,
                          color: headerFg,
                          size: 22,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Isi Card Pengaturan
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 16, 22, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Bagian Profil -> Saldo Awal
                    Center(
                      child: Text(
                        'Profil',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    if (widget.hasSetInitialBalance) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: fieldBg.withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: borderColor.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Saldo tersimpan',
                              style: TextStyle(
                                color: textColor.withValues(alpha: 0.8),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              previewBalanceText,
                              style: TextStyle(
                                color: textColor,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Saldo Awal',
                          style: TextStyle(
                            color: textColor,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            setState(() => _isBalanceHidden = !_isBalanceHidden);
                          },
                          child: Row(
                            children: [
                              Icon(
                                _isBalanceHidden
                                    ? Icons.visibility_off_rounded
                                    : Icons.visibility_rounded,
                                size: 17,
                                color: textColor,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _isBalanceHidden ? 'Tampilkan' : 'Sembunyikan',
                                style: TextStyle(
                                  color: textColor.withValues(alpha: 0.8),
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _balanceController,
                      obscureText: _isBalanceHidden,
                      obscuringCharacter: '•',
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        _ThousandsFormatter(),
                      ],
                      onSubmitted: (_) => FocusScope.of(context).unfocus(),
                      style: TextStyle(
                        color: textColor,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                      decoration: InputDecoration(
                        prefixText: 'Rp. ',
                        prefixStyle: TextStyle(
                          color: textColor.withValues(alpha: 0.75),
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(
                              () => _isBalanceHidden = !_isBalanceHidden,
                            );
                          },
                          icon: Icon(
                            _isBalanceHidden
                                ? Icons.visibility_off_rounded
                                : Icons.visibility_rounded,
                            color: textColor,
                            size: 19,
                          ),
                        ),
                        hintText: '0',
                        hintStyle: TextStyle(
                          color: textColor.withValues(alpha: 0.4),
                        ),
                        filled: true,
                        fillColor: fieldBg,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: borderColor, width: 1.2),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: borderColor, width: 1.8),
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // 2. Bagian Audio -> Slider Suara & Lagu
                    Center(
                      child: Text(
                        'Audio',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildAudioSlider(
                      label: 'Suara',
                      value: _draftSfxVolume,
                      textColor: textColor,
                      trackColor: borderColor,
                      thumbColor: fieldBg,
                      onChanged: (val) => setState(() => _draftSfxVolume = val),
                    ),
                    const SizedBox(height: 8),
                    _buildAudioSlider(
                      label: 'Lagu',
                      value: _draftBgmVolume,
                      textColor: textColor,
                      trackColor: borderColor,
                      thumbColor: fieldBg,
                      onChanged: (val) => setState(() => _draftBgmVolume = val),
                    ),

                    const SizedBox(height: 18),

                    // 3. Bagian Tema -> Light Mode / Dark Mode
                    Center(
                      child: Text(
                        'Tema',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _buildThemeOption(
                            label: 'Light Mode',
                            icon: Icons.wb_sunny_rounded,
                            isSelected: !_draftIsDark,
                            activeBg: headerBg,
                            activeFg: headerFg,
                            inactiveBg: fieldBg,
                            inactiveFg: textColor,
                            borderColor: borderColor,
                            onTap: () => setState(() => _draftIsDark = false),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildThemeOption(
                            label: 'Dark Mode',
                            icon: Icons.dark_mode_rounded,
                            isSelected: _draftIsDark,
                            activeBg: headerBg,
                            activeFg: headerFg,
                            inactiveBg: fieldBg,
                            inactiveFg: textColor,
                            borderColor: borderColor,
                            onTap: () => setState(() => _draftIsDark = true),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 22),

                    // 4. Tombol Konfirmasi Simpan Pengaturan
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _handleSave,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: headerBg,
                          foregroundColor: headerFg,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'Simpan Pengaturan',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThemeOption({
    required String label,
    required IconData icon,
    required bool isSelected,
    required Color activeBg,
    required Color activeFg,
    required Color inactiveBg,
    required Color inactiveFg,
    required Color borderColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
        decoration: BoxDecoration(
          color: isSelected ? activeBg : inactiveBg,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: borderColor,
            width: isSelected ? 1.6 : 1.1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? activeFg : inactiveFg,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? activeFg : inactiveFg,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAudioSlider({
    required String label,
    required double value,
    required Color textColor,
    required Color trackColor,
    required Color thumbColor,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: textColor,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Text(
              '0%',
              style: TextStyle(
                color: textColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            Expanded(
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 7,
                  activeTrackColor: trackColor,
                  inactiveTrackColor: thumbColor,
                  thumbColor: thumbColor,
                  overlayShape: SliderComponentShape.noOverlay,
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 7,
                    elevation: 1.5,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Slider(
                    value: value.clamp(0.0, 1.0),
                    onChanged: onChanged,
                  ),
                ),
              ),
            ),
            Text(
              '100%',
              style: TextStyle(
                color: textColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ThousandsFormatter extends TextInputFormatter {
  final NumberFormat _formatter = NumberFormat.decimalPattern('id_ID');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) return newValue.copyWith(text: '');
    final number = int.tryParse(newValue.text.replaceAll('.', ''));
    if (number == null) return oldValue;

    final formatted = _formatter.format(number);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
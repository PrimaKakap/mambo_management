// lib/core/widgets/settings/settings_card.dart
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import '../../theme/app_colors.dart';
import '../../utils/formatters.dart';

class SettingsCard extends StatefulWidget {
  final double initialBalance;
  final bool hasSetInitialBalance;
  final double sfxVolume;
  final double bgmVolume;
  final bool useCustomBgm;
  final String? customBgmName;
  final bool hasSavedCustomBgm;
  final bool isDarkMode;
  final Future<void> Function({
    required double? initialBalance,
    required double sfxVolume,
    required double bgmVolume,
    required bool useCustomBgm,
    String? stagedNewFilePath,
    String? stagedNewFileName,
    required bool isDarkMode,
    required bool shouldResetAllData,
  }) onSave;
  final VoidCallback onClose;

  const SettingsCard({
    super.key,
    required this.initialBalance,
    required this.hasSetInitialBalance,
    required this.sfxVolume,
    required this.bgmVolume,
    required this.useCustomBgm,
    this.customBgmName,
    this.hasSavedCustomBgm = false,
    required this.isDarkMode,
    required this.onSave,
    required this.onClose,
  });

  @override
  State<SettingsCard> createState() => _SettingsCardState();
}

class _SettingsCardState extends State<SettingsCard> {
  static const int _maxAudioBytes = 10 * 1024 * 1024; // 10 MB

  late final TextEditingController _balanceController;
  final ScrollController _scrollController = ScrollController();
  final NumberFormat _formatter = NumberFormat.decimalPattern('id_ID');

  bool _isBalanceHidden = true;
  bool _isSaving = false;

  late double _draftSfxVolume;
  late double _draftBgmVolume;
  late bool _draftIsDark;

  // State draft untuk lagu custom
  late bool _draftUseCustomBgm;
  String? _draftCustomSongName;
  String? _draftStagedFilePath;

  // State draft untuk reset data (hanya dieksekusi jika Simpan Pengaturan ditekan)
  bool _pendingResetData = false;

  bool get _hasAvailableCustomSong =>
      (_draftStagedFilePath != null && _draftStagedFilePath!.isNotEmpty) ||
      (widget.hasSavedCustomBgm &&
          (_draftCustomSongName?.isNotEmpty ?? false));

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
    _draftUseCustomBgm = widget.useCustomBgm && widget.hasSavedCustomBgm;
    _draftCustomSongName = widget.customBgmName;
  }

  @override
  void dispose() {
    _balanceController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _showFeedbackMessage(String message, {bool isError = true}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 12.5,
            ),
          ),
          backgroundColor:
              isError ? AppColors.dangerRed : AppColors.brownPrimary,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );
  }

  Future<void> _pickCustomAudioFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.audio,
        allowMultiple: false,
      );

      if (result == null || result.files.isEmpty) return;

      final picked = result.files.single;
      final filePath = picked.path;

      if (filePath == null || filePath.isEmpty) {
        _showFeedbackMessage('Gagal membaca lokasi file audio.');
        return;
      }

      final file = File(filePath);
      if (!file.existsSync()) {
        _showFeedbackMessage('File audio tidak ditemukan di perangkat.');
        return;
      }

      // Validasi ukuran wajib <= 10 MB menggunakan file.lengthSync()
      final int fileSizeBytes = file.lengthSync();
      if (fileSizeBytes > _maxAudioBytes) {
        _showFeedbackMessage(
          'Ukuran lagu melebihi batas maksimal 10 MB. Lagu batal ditambahkan.',
        );
        return;
      }

      final displayName = picked.name.trim().isNotEmpty
          ? picked.name.trim()
          : p.basename(filePath);

      setState(() {
        _draftStagedFilePath = filePath;
        _draftCustomSongName = displayName;
        _draftUseCustomBgm = true;
      });
    } catch (e) {
      _showFeedbackMessage('Gagal memilih file audio: $e');
    }
  }

  Future<void> _showConfirmResetDialog() async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dialogBg = isDark ? AppColors.brownPrimary : AppColors.creamSurface;
    final titleColor = isDark ? Colors.white : AppColors.brownPrimary;
    final descColor = isDark
        ? Colors.white.withValues(alpha: 0.85)
        : AppColors.brownPrimary.withValues(alpha: 0.85);

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (dialogCtx) {
        return AlertDialog(
          backgroundColor: dialogBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Hapus Seluruh Data?',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: titleColor,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          content: Text(
            'Apakah Anda yakin ingin menghapus seluruh data pencatatan? Data yang terhapus akan hilang secara permanen setelah Anda menekan Simpan Pengaturan.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: descColor,
              fontSize: 13,
              height: 1.4,
              fontWeight: FontWeight.w500,
            ),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
          actions: [
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(dialogCtx).pop(false),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.brownPrimary,
                      side: const BorderSide(
                        color: AppColors.brownPrimary,
                        width: 1.2,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Tidak',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(dialogCtx).pop(true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.dangerRed,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Ya',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      setState(() {
        _pendingResetData = true;
        _balanceController.clear();
        _draftSfxVolume = 0.80;
        _draftBgmVolume = 0.45;
        _draftUseCustomBgm = false;
        _draftCustomSongName = null;
        _draftStagedFilePath = null;
        _draftIsDark = false;
      });
    }
  }

  Future<void> _handleSave() async {
    if (_isSaving) return;

    final raw = _balanceController.text.replaceAll('.', '').trim();
    double? parsedBalance;

    if (raw.isNotEmpty) {
      parsedBalance = double.tryParse(raw) ?? 0.0;
    } else if (widget.hasSetInitialBalance) {
      parsedBalance = 0.0;
    }

    FocusScope.of(context).unfocus();
    setState(() => _isSaving = true);

    try {
      await widget.onSave(
        initialBalance: parsedBalance,
        sfxVolume: _draftSfxVolume,
        bgmVolume: _draftBgmVolume,
        useCustomBgm: _draftUseCustomBgm,
        stagedNewFilePath: _draftStagedFilePath,
        stagedNewFileName: _draftCustomSongName,
        isDarkMode: _draftIsDark,
        shouldResetAllData: _pendingResetData,
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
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

    return Container(
      width: double.infinity,
      height: double.infinity,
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
      child: Column(
        children: [
          // 1. Header Card Pengaturan (Tetap di Atas)
          Container(
            width: double.infinity,
            color: headerBg,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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

          // 2. Konten Card yang Dapat Di-scroll Tanpa Mengubah Ukuran Card
          Expanded(
            child: RawScrollbar(
              controller: _scrollController,
              thumbVisibility: true,
              thickness: 3.5,
              radius: const Radius.circular(4),
              thumbColor: borderColor.withValues(alpha: 0.75),
              padding: const EdgeInsets.only(right: 5, top: 8, bottom: 8),
              child: SingleChildScrollView(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                padding: const EdgeInsets.fromLTRB(22, 16, 22, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Bagian Profil -> Saldo Awal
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

                    if (widget.hasSetInitialBalance && !_pendingResetData) ...[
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
                            setState(
                                () => _isBalanceHidden = !_isBalanceHidden);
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

                    const SizedBox(height: 20),

                    // Bagian Audio -> Slider Suara, Slider Lagu, Pilihan Lagu Default / Custom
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
                    const SizedBox(height: 10),
                    _buildAudioSlider(
                      label: 'Suara',
                      value: _draftSfxVolume,
                      textColor: textColor,
                      trackColor: borderColor,
                      thumbColor: fieldBg,
                      onChanged: (val) => setState(() => _draftSfxVolume = val),
                    ),
                    const SizedBox(height: 10),
                    _buildAudioSlider(
                      label: 'Lagu',
                      value: _draftBgmVolume,
                      textColor: textColor,
                      trackColor: borderColor,
                      thumbColor: fieldBg,
                      onChanged: (val) => setState(() => _draftBgmVolume = val),
                    ),
                    const SizedBox(height: 14),

                    // Opsi 1: Lagu Default
                    _buildSongSelectionCheckboxRow(
                      isChecked: !_draftUseCustomBgm,
                      activeBg: headerBg,
                      activeFg: headerFg,
                      uncheckedBg: fieldBg,
                      borderColor: borderColor,
                      onToggle: () {
                        setState(() => _draftUseCustomBgm = false);
                      },
                      content: GestureDetector(
                        onTap: () {
                          setState(() => _draftUseCustomBgm = false);
                        },
                        child: Text(
                          'Lagu Default',
                          style: TextStyle(
                            color: textColor,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Opsi 2: Lagu Custom (Upload pertama kali vs Sudah pernah upload)
                    _buildSongSelectionCheckboxRow(
                      isChecked: _draftUseCustomBgm && _hasAvailableCustomSong,
                      activeBg: headerBg,
                      activeFg: headerFg,
                      uncheckedBg: fieldBg,
                      borderColor: borderColor,
                      onToggle: () {
                        if (_hasAvailableCustomSong) {
                          setState(() => _draftUseCustomBgm = true);
                        } else {
                          _pickCustomAudioFile();
                        }
                      },
                      content: _hasAvailableCustomSong
                          ? Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(() => _draftUseCustomBgm = true);
                                    },
                                    child: Text(
                                      _draftCustomSongName ??
                                          'Lagu_upload_by_user.mp3',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: textColor,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                InkWell(
                                  onTap: _pickCustomAudioFile,
                                  borderRadius: BorderRadius.circular(9),
                                  child: Container(
                                    width: 68,
                                    height: 34,
                                    decoration: BoxDecoration(
                                      color: fieldBg,
                                      borderRadius: BorderRadius.circular(9),
                                      border: Border.all(
                                        color: borderColor,
                                        width: 1.2,
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: Icon(
                                      Icons.file_upload_outlined,
                                      size: 19,
                                      color: textColor,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : InkWell(
                              onTap: _pickCustomAudioFile,
                              borderRadius: BorderRadius.circular(9),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: fieldBg,
                                  borderRadius: BorderRadius.circular(9),
                                  border: Border.all(
                                    color: borderColor,
                                    width: 1.2,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.file_upload_outlined,
                                      size: 18,
                                      color: textColor,
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(
                                        'Upload lagu dari files ponsel (Max 10mb)',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: textColor,
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                    ),

                    const SizedBox(height: 20),

                    // Bagian Tema -> Light Mode / Dark Mode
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

                    const SizedBox(height: 20),

                    // Bagian Data -> Hapus Data (Reset ke Setelan Default)
                    Center(
                      child: Text(
                        'Data',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Center(
                      child: ElevatedButton(
                        onPressed: _showConfirmResetDialog,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.dangerRed,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 38,
                            vertical: 11,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'Hapus data',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    if (_pendingResetData) ...[
                      const SizedBox(height: 8),
                      Center(
                        child: Text(
                          'Data ditandai untuk direset. Tekan Simpan Pengaturan untuk menerapkan.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: isDark
                                ? const Color(0xFFFCA5A5)
                                : AppColors.dangerRed,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),

          // 3. Tombol Simpan Pengaturan (Terkunci di Bawah Card, Tidak Terkena Scroll)
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 18),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _handleSave,
                style: ElevatedButton.styleFrom(
                  backgroundColor: headerBg,
                  foregroundColor: headerFg,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: _isSaving
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: headerFg,
                        ),
                      )
                    : const Text(
                        'Simpan Pengaturan',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSongSelectionCheckboxRow({
    required bool isChecked,
    required Color activeBg,
    required Color activeFg,
    required Color uncheckedBg,
    required Color borderColor,
    required VoidCallback onToggle,
    required Widget content,
  }) {
    return Row(
      children: [
        GestureDetector(
          onTap: onToggle,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: isChecked ? activeBg : uncheckedBg,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: isChecked
                    ? activeBg
                    : borderColor.withValues(alpha: 0.25),
                width: 1.2,
              ),
            ),
            alignment: Alignment.center,
            child: isChecked
                ? Icon(
                    Icons.check_rounded,
                    size: 17,
                    color: activeFg,
                  )
                : null,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(child: content),
      ],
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
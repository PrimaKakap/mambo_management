//lib/pages/main_shell/main_shell_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/navigation/mambo_bottom_navbar.dart';
import '../detail/bloc/detail_bloc.dart';
import '../detail/bloc/detail_event.dart';
import '../detail/detail_page.dart';
import '../homepage/homepage.dart';
import '../rekap/bloc/rekap_bloc.dart';
import '../rekap/bloc/rekap_event.dart';
import '../rekap/rekap_page.dart';

class MainShellPage extends StatefulWidget {
  const MainShellPage({super.key});

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  late final PageController _pageController;
  late final DetailBloc _detailBloc;
  late final RekapBloc _rekapBloc;
  int _currentIndex = 1;
  bool _isSettingsOpen = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 1);
    _detailBloc = DetailBloc()..add(LoadTodayDetail());
    _rekapBloc = RekapBloc()..add(LoadRekapData());
  }

  @override
  void dispose() {
    _pageController.dispose();
    _detailBloc.close();
    _rekapBloc.close();
    super.dispose();
  }

  void _animateToPage(int index) {
    if (_isSettingsOpen) return;
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _detailBloc),
        BlocProvider.value(value: _rekapBloc),
      ],
      child: Scaffold(
        backgroundColor:
            isDark ? AppColors.darkBackground : AppColors.lightBackground,
        body: PageView(
          controller: _pageController,
          // Kunci geseran ke Rekap maupun Detail saat Pengaturan terbuka
          physics: _isSettingsOpen
              ? const NeverScrollableScrollPhysics()
              : const BouncingScrollPhysics(),
          onPageChanged: (index) {
            setState(() => _currentIndex = index);
            if (index == 0) {
              _rekapBloc.add(LoadRekapData());
            } else if (index == 2) {
              _detailBloc.add(LoadTodayDetail());
            }
          },
          children: [
            // Index 0: Halaman Rekap
            const RekapPage(),

            // Index 1: Homepage
            Homepage(
              onNavigateToDetail: () => _animateToPage(2),
              onNavigateToRekap: () => _animateToPage(0),
              onSettingsVisibilityChanged: (isOpen) {
                if (_isSettingsOpen != isOpen) {
                  setState(() => _isSettingsOpen = isOpen);
                }
              },
            ),

            // Index 2: Halaman Detail
            DetailPage(
              onBackToHome: () => _animateToPage(1),
            ),
          ],
        ),
        bottomNavigationBar: IgnorePointer(
          ignoring: _isSettingsOpen,
          child: MamboBottomNavbar(
            currentIndex: _currentIndex,
            onTap: _animateToPage,
          ),
        ),
      ),
    );
  }
}
//lib/pages/main_shell/main_shell_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/navigation/mambo_bottom_navbar.dart';
import '../detail/bloc/detail_bloc.dart';
import '../detail/bloc/detail_event.dart';
import '../detail/detail_page.dart';
import '../homepage/homepage.dart';

class MainShellPage extends StatefulWidget {
  const MainShellPage({super.key});

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  late final PageController _pageController;
  late final DetailBloc _detailBloc;
  int _currentIndex = 1; // Default di tengah (Homepage)

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 1);
    _detailBloc = DetailBloc()..add(LoadTodayDetail());
  }

  @override
  void dispose() {
    _pageController.dispose();
    _detailBloc.close();
    super.dispose();
  }

  void _animateToPage(int index) {
    if (index == 2) {
      _detailBloc.add(LoadTodayDetail());
    }
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _detailBloc,
      child: Scaffold(
        body: PageView(
          controller: _pageController,
          physics: const BouncingScrollPhysics(),
          onPageChanged: (index) {
            setState(() => _currentIndex = index);
            if (index == 2) {
              _detailBloc.add(LoadTodayDetail());
            }
          },
          children: [
            // Index 0: Placeholder Rekap (akan digarap tahap berikutnya)
            const _RekapPlaceholderView(),

            // Index 1: Homepage
            Homepage(
              onNavigateToDetail: () => _animateToPage(2),
              onNavigateToRekap: () => _animateToPage(0),
            ),

            // Index 2: Detail Page
            DetailPage(
              onBackToHome: () => _animateToPage(1),
            ),
          ],
        ),
        // Navbar berada di level induk: selalu di depan & tidak ikut tergeser animasi halaman
        bottomNavigationBar: MamboBottomNavbar(
          currentIndex: _currentIndex,
          onTap: _animateToPage,
        ),
      ),
    );
  }
}

class _RekapPlaceholderView extends StatelessWidget {
  const _RekapPlaceholderView();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.brownPrimary;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: Container(
          color: AppColors.brownPrimary,
          child: const SafeArea(
            bottom: false,
            child: SizedBox(
              height: 56,
              child: Center(
                child: Text(
                  'Rekap',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      body: Center(
        child: Text(
          'Halaman Rekap akan dibuat pada tahap berikutnya.\nUsap ke kiri untuk kembali ke Beranda.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: textColor.withValues(alpha: 0.75),
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
//lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'pages/homepage/bloc/homepage_bloc.dart';
import 'pages/homepage/bloc/homepage_event.dart';
import 'pages/main_shell/main_shell_page.dart';
import 'providers/audio_provider.dart';
import 'providers/theme_provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AudioProvider()),
        BlocProvider(create: (_) => HomepageBloc()..add(LoadHomepageData())),
      ],
      child: const MamboManajemenApp(),
    ),
  );
}

class MamboManajemenApp extends StatelessWidget {
  const MamboManajemenApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return MaterialApp(
      title: 'Mambo Manajemen',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.themeMode,
      home: const MainShellPage(),
    );
  }
}
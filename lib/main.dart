// Main entry point for the ISET Portal application. 
// It initializes localization, configures global light and dark themes, 
// and sets up the root MaterialApp routing to the initial LoginPage.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:easy_localization/easy_localization.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/theme_provider.dart';
import 'features/auth/login_page.dart';
import 'navigation/app_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('fr'), Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      startLocale: const Locale('en'),
      child: const IsetPortalApp(),
    ),
  );
}

class IsetPortalApp extends StatefulWidget {
  const IsetPortalApp({super.key});

  @override
  State<IsetPortalApp> createState() => _IsetPortalAppState();
}

class _IsetPortalAppState extends State<IsetPortalApp> {
  void _onThemeChanged() {
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    themeProvider.addListener(_onThemeChanged);
  }

  @override
  void dispose() {
    themeProvider.removeListener(_onThemeChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ISET Portal',
      
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,

      themeMode: themeProvider.themeMode,
      themeAnimationDuration: Duration.zero,

      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: AppColors.slateBg,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.navy),
        textTheme: GoogleFonts.plusJakartaSansTextTheme(),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: AppColors.textMain,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
        ),
        cardColor: Colors.white,
        dividerColor: Colors.grey.withValues(alpha: 0.1),
        dialogTheme: const DialogThemeData(
          backgroundColor: Colors.white,
        ),
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: CupertinoPageTransitionsBuilder(),
            TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          },
        ),
      ),

      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.darkBg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.accentBlue,
          brightness: Brightness.dark,
          surface: AppColors.darkSurface,
        ),
        textTheme: GoogleFonts.plusJakartaSansTextTheme(
          ThemeData(brightness: Brightness.dark).textTheme,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.darkSurface,
          foregroundColor: AppColors.darkTextMain,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          iconTheme: IconThemeData(color: AppColors.darkTextMain),
        ),
        cardColor: AppColors.darkCard,
        dividerColor: AppColors.darkDivider,
        dialogTheme: const DialogThemeData(
          backgroundColor: AppColors.darkCard,
        ),
        listTileTheme: const ListTileThemeData(
          textColor: AppColors.darkTextMain,
          iconColor: AppColors.darkTextMuted,
        ),
        switchTheme: SwitchThemeData(
          thumbColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return AppColors.accentBlue;
            return AppColors.darkTextMuted;
          }),
          trackColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return AppColors.accentBlue.withValues(alpha: 0.4);
            return AppColors.darkDivider;
          }),
        ),
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: CupertinoPageTransitionsBuilder(),
            TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          },
        ),
      ),
      home: const LoginPage(),
    );
  }
}
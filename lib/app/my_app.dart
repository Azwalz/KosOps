import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:tes/app/app_router.dart';
import 'package:tes/l10n/app_localizations.dart';
import 'package:tes/shared/services/language_service.dart';
import 'package:tes/shared/services/locator.dart';
import 'package:tes/shared/services/theme_service.dart';
import 'package:tes/shared/theme/app_theme_new.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeService = getIt<ThemeService>();
    final languageService = getIt<LanguageService>();

    return AnimatedBuilder(
      animation: Listenable.merge([themeService, languageService]),
      builder: (context, child) {
        return ResponsiveSizer(
          builder: (context, orientation, screenType) {
            return MaterialApp.router(
              routerConfig: appRouter,
              debugShowCheckedModeBanner: false,
              title: 'Aplikasi Kost',
              themeMode: themeService.themeMode,
              theme: AppTheme.lightTheme.copyWith(
                textTheme: GoogleFonts.interTextTheme(
                  AppTheme.lightTheme.textTheme,
                ),
              ),
              darkTheme: AppTheme.darkTheme.copyWith(
                textTheme: GoogleFonts.interTextTheme(
                  AppTheme.darkTheme.textTheme,
                ),
              ),
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: const [
                Locale('en', ''), // English
                Locale('id', ''), // Indonesian
              ],
              locale: languageService.locale,
            );
          },
        );
      },
    );
  }
}

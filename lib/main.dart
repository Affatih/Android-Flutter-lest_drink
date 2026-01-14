import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';
import 'package:easy_localization/easy_localization.dart'; // Tambahkan ini
import '../core/app_export.dart';
import '../widgets/custom_error_widget.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized(); // Inisialisasi i18n

  bool _hasShownError = false;

  ErrorWidget.builder = (FlutterErrorDetails details) {
    if (!_hasShownError) {
      _hasShownError = true;
      Future.delayed(Duration(seconds: 5), () {
        _hasShownError = false;
      });
      return CustomErrorWidget(errorDetails: details);
    }
    return SizedBox.shrink();
  };

  // Lock Orientation & Run App
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]).then((
    value,
  ) {
    runApp(
      EasyLocalization(
        supportedLocales: const [
          Locale('en'),
          Locale('id'),
          Locale('ko'),
          Locale('ja'),
          Locale('zh'),
        ],
        path: 'assets/lang',
        fallbackLocale: const Locale('en'), // Samain cuma pake lang code
        useOnlyLangCode:
            true, // WAJIB TRUE karena nama file lu en.json, ja.json, dsb.
        child: MyApp(),
      ),
    );
  });
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    TextTheme getDynamicTextTheme() {
      final languageCode = context.locale.languageCode;

      if (languageCode == 'ko')
        return GoogleFonts.notoSansKrTextTheme(); // Korea
      if (languageCode == 'ja')
        return GoogleFonts.notoSansJpTextTheme(); // Jepang
      if (languageCode == 'zh')
        return GoogleFonts.notoSansScTextTheme(); // Mandarin

      // Default untuk Indonesia & Inggris (pake font tema asli lu)
      return AppTheme.lightTheme.textTheme;
    }

    return Sizer(
      builder: (context, orientation, screenType) {
        return MaterialApp(
          title: 'let_s_drink',
          // Tambahkan 3 baris di bawah ini agar integrasi i18n aktif
          localizationsDelegates: context.localizationDelegates,
          supportedLocales: context.supportedLocales,
          locale: context.locale,

          theme: AppTheme.lightTheme.copyWith(textTheme: getDynamicTextTheme()),
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.light,
          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(1.0)),
              child: child!,
            );
          },
          debugShowCheckedModeBanner: false,
          routes: AppRoutes.routes,
          initialRoute: AppRoutes.initial,
        );
      },
    );
  }
}

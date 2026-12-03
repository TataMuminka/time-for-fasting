import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:watch_it/watch_it.dart';

import 'controllers/app_controller.dart';
import 'router.dart';
import 'theme.dart';

class CzasNaPostApp extends WatchingWidget {
  const CzasNaPostApp({super.key});

  @override
  Widget build(BuildContext context) {
    final app = watchIt<AppController>();
    final localization = EasyLocalization.of(context);
    return MaterialApp.router(
      title: 'app_name'.tr(),
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(
        option: app.themeOption,
        materialYou: app.materialYouEnabled ? app.materialYouColors : null,
      ),
      darkTheme: AppTheme.dark(
        option: app.themeOption,
        materialYou: app.materialYouEnabled ? app.materialYouColors : null,
      ),
      themeMode: app.themeMode,
      locale: app.locale,
      supportedLocales:
          localization?.supportedLocales ??
          const [Locale('pl'), Locale('en'), Locale('hi'), Locale('de')],
      localizationsDelegates: localization?.delegates ?? const [],
      routerConfig: appRouter,
    );
  }
}

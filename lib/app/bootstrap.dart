import 'dart:io';

import 'package:drift/native.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:watch_it/watch_it.dart';

import '../data/repositories/settings_repository.dart';
import '../data/db/app_database.dart';
import '../data/db/repositories.dart';
import '../data/services/backup_service.dart';
import '../data/services/native_bridge.dart';
import '../data/services/notification_service.dart';
import '../features/fasting/fast_controller.dart';
import '../features/onboarding/onboarding_controller.dart';
import '../features/plans/plan_controller.dart';
import '../features/tracking/tracking_controller.dart';
import 'app.dart';
import 'locale_resolution.dart';
import 'controllers/app_controller.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await initializeDateFormatting();

  final prefs = await SharedPreferences.getInstance();
  final settings = SettingsRepository(prefs);
  final native = NativeBridge();

  final appController = AppController(settings, native);
  await appController.init();

  final documents = await getApplicationDocumentsDirectory();
  final db = AppDatabase(
    // Queries and the import run on a background isolate; the UI isolate only
    // waits for results, so a large history cannot stall the frame loop.
    NativeDatabase.createInBackground(
      File(p.join(documents.path, 'czas_na_post.sqlite')),
    ),
  );

  final fastRepository = FastRepository(db);
  final planRepository = PlanRepository(db);
  final planTemplateRepository = PlanTemplateRepository(db);
  final trackingRepository = TrackingRepository(db);
  await fastRepository.load();
  await planRepository.load();
  await planTemplateRepository.load();
  await trackingRepository.load();

  final notifications = NotificationService();
  await notifications.init();

  final planController = PlanController(
    planRepository,
    planTemplateRepository,
    settings,
  );
  await planController.init();

  final fastController = FastController(
    fastRepository,
    planController,
    settings,
    notifications,
    appController,
  );
  await fastController.init();

  final trackingController = TrackingController(trackingRepository);
  await trackingController.init();

  final onboardingController = OnboardingController(settings);
  await onboardingController.load();

  di.registerSingleton<AppDatabase>(db);
  di.registerSingleton<FastRepository>(fastRepository);
  di.registerSingleton<PlanRepository>(planRepository);
  di.registerSingleton<PlanTemplateRepository>(planTemplateRepository);
  di.registerSingleton<TrackingRepository>(trackingRepository);
  di.registerSingleton<SettingsRepository>(settings);
  di.registerSingleton<BackupService>(BackupService(db, settings));
  di.registerSingleton<AppController>(appController);
  di.registerSingleton<PlanController>(planController);
  di.registerSingleton<FastController>(fastController);
  di.registerSingleton<TrackingController>(trackingController);
  di.registerSingleton<OnboardingController>(onboardingController);
  di.registerSingleton<NotificationService>(notifications);
  di.registerSingleton<NativeBridge>(native);

  runApp(
    EasyLocalization(
      supportedLocales: [
        for (final code in supportedLanguageCodes) Locale(code),
      ],
      path: 'assets/translations',
      fallbackLocale: const Locale('pl'),
      startLocale: appController.locale,
      saveLocale: true,
      child: const CzasNaPostApp(),
    ),
  );
}

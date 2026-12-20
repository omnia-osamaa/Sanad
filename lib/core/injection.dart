import 'dart:async';

import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'settings/settings_cubit.dart';

import '../features/contact/data/contact_repository.dart';
import '../features/medicines/data/audio_service.dart';
import '../features/medicines/data/medicine_repository.dart';
import '../features/medicines/data/notification_service.dart';
import '../features/medicines/presentation/medicines_cubit.dart';
import '../features/reader/data/ocr_service.dart';
import '../features/reader/data/tts_service.dart';
import '../features/reader/presentation/reader_cubit.dart';

final GetIt sl = GetIt.instance;

Future<void> configureDependencies() async {
  final prefs = await SharedPreferences.getInstance();
  final notifications = NotificationService();
  final tts = TtsService();

  final settings = SettingsCubit(prefs);

  sl
    ..registerSingleton<SharedPreferences>(prefs)
    ..registerSingleton<SettingsCubit>(settings)
    ..registerSingleton<NotificationService>(notifications)
    ..registerSingleton<TtsService>(tts)
    ..registerSingleton<AudioService>(AudioService())
    ..registerLazySingleton<OcrService>(() => OcrService())
    ..registerLazySingleton<MedicineRepository>(() => MedicineRepository(sl()))
    ..registerLazySingleton<ContactRepository>(() => ContactRepository(sl()))
    ..registerFactory<ReaderCubit>(() => ReaderCubit(sl(), sl()))
    ..registerFactory<MedicinesCubit>(() => MedicinesCubit(sl(), sl()));

  // Initialize platform services without blocking the first frame.
  unawaited(_initServices(notifications, tts, settings.state.languageCode));
}

Future<void> _initServices(
  NotificationService notifications,
  TtsService tts,
  String languageCode,
) async {
  await Future.wait([
    notifications.init(),
    tts.init(languageCode: languageCode),
  ]);
  // Re-schedule saved reminders on every start (same id = replaces the old one).
  final medicines = await sl<MedicineRepository>().getAll();
  for (final m in medicines) {
    await notifications.scheduleDaily(m);
  }
}

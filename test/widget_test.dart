import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sanad/core/injection.dart';
import 'package:sanad/core/settings/settings_cubit.dart';
import 'package:sanad/core/theme.dart';
import 'package:sanad/features/contact/data/contact_repository.dart';
import 'package:sanad/features/contact/domain/family_contact.dart';
import 'package:sanad/features/contact/presentation/contact_page.dart';
import 'package:sanad/features/home/home_page.dart';
import 'package:sanad/features/medicines/data/audio_service.dart';
import 'package:sanad/features/medicines/data/demo_data_service.dart';
import 'package:sanad/features/medicines/data/medicine_repository.dart';
import 'package:sanad/features/medicines/data/notification_service.dart';
import 'package:sanad/features/medicines/domain/medicine.dart';
import 'package:sanad/features/medicines/presentation/add_medicine_page.dart';
import 'package:sanad/features/medicines/presentation/medicines_cubit.dart';
import 'package:sanad/features/medicines/presentation/medicines_page.dart';
import 'package:sanad/features/medicines/presentation/weekly_log_page.dart';
import 'package:sanad/features/reader/data/ocr_service.dart';
import 'package:sanad/features/reader/data/tts_service.dart';
import 'package:sanad/features/reader/presentation/reader_cubit.dart';
import 'package:sanad/features/reader/presentation/reader_page.dart';
import 'package:sanad/features/settings/settings_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('Medicine survives a JSON round trip with multiple doses', () {
    const medicine = Medicine(
      id: 7,
      name: 'Blood pressure pill',
      note: 'After breakfast',
      hour: 8,
      minute: 5,
      times: [
        MedicineTime(hour: 8, minute: 5),
        MedicineTime(hour: 20, minute: 30),
      ],
      photoPath: '/photo.jpg',
      voicePath: '/voice.m4a',
      lastTaken: '2026-12-15',
      takenHistory: {
        '2026-12-15': ['08:05'],
      },
      remainingPills: 4,
    );
    final decoded = Medicine.fromJson(medicine.toJson());
    expect(decoded, medicine);
    expect(decoded.isLowStock, isTrue);
    expect(decoded.takenCountOn(DateTime(2026, 12, 15)), 1);
    expect(decoded.takenOn(DateTime(2026, 12, 15)), isFalse);
  });

  test('timeLabel uses a 12-hour clock', () {
    expect(
      const Medicine(id: 1, name: 'a', hour: 8, minute: 5).timeLabel,
      '8:05 AM',
    );
    expect(
      const Medicine(id: 1, name: 'a', hour: 0, minute: 0).timeLabel,
      '12:00 AM',
    );
    expect(
      const Medicine(id: 1, name: 'a', hour: 13, minute: 30).timeLabel,
      '1:30 PM',
    );
  });

  test('takenOn only matches the day it was marked (legacy)', () {
    final day = DateTime(2026, 12, 15);
    final medicine = const Medicine(id: 1, name: 'a', hour: 9, minute: 0)
        .copyWith(lastTaken: Medicine.dayKey(day));
    expect(medicine.takenOn(day), isTrue);
    expect(medicine.takenOn(day.add(const Duration(days: 1))), isFalse);
  });

  test('ContactRepository migrates legacy keys and handles primary', () async {
    SharedPreferences.setMockInitialValues({
      'contact_name': 'Ahmed',
      'contact_number': '01001234567',
    });
    final prefs = await SharedPreferences.getInstance();
    final repo = ContactRepository(prefs);

    expect(repo.primary?.name, 'Ahmed');
    await repo.upsert(
      const FamilyContact(
        id: 2,
        name: 'Sara',
        number: '01119876543',
        relation: 'Daughter',
        isPrimary: true,
      ),
    );
    expect(repo.primary?.name, 'Sara');
    expect(repo.getAll().length, 2);
  });

  test('Default language is Arabic and time formats localize cleanly', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsCubit(prefs);
    expect(settings.state.languageCode, 'ar');
    expect(settings.state.isArabic, isTrue);

    const morning = MedicineTime(hour: 8, minute: 0);
    const afternoon = MedicineTime(hour: 14, minute: 0);
    expect(morning.formatLabel(isArabic: true), '8:00 ص');
    expect(afternoon.formatLabel(isArabic: true), '2:00 م');
    expect(morning.formatLabel(isArabic: false), '8:00 AM');
  });

  testWidgets(
      'Demo data has 95% adherence and Add medicine never overlaps All taken today',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await sl.reset();
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    sl
      ..registerSingleton<SharedPreferences>(prefs)
      ..registerSingleton<SettingsCubit>(SettingsCubit(prefs))
      ..registerSingleton<NotificationService>(NotificationService())
      ..registerSingleton<TtsService>(TtsService())
      ..registerSingleton<AudioService>(AudioService())
      ..registerLazySingleton<OcrService>(() => OcrService())
      ..registerLazySingleton<MedicineRepository>(() => MedicineRepository(sl()))
      ..registerLazySingleton<ContactRepository>(() => ContactRepository(sl()))
      ..registerFactory<ReaderCubit>(() => ReaderCubit(sl(), sl()))
      ..registerFactory<MedicinesCubit>(() => MedicinesCubit(sl(), sl()));

    await DemoDataService.loadDemoData();
    final meds = await sl<MedicineRepository>().getAll();
    expect(meds.length, 3);
    expect(meds.any((m) => m.name.contains('Candesartan')), isTrue);
    expect(meds.any((m) => m.hour == 3), isFalse);

    final today = DateTime.now();
    final days = List.generate(
      7,
      (i) => DateTime(today.year, today.month, today.day)
          .subtract(Duration(days: 6 - i)),
    );
    var totalTaken = 0;
    var totalPossible = 0;
    for (final m in meds) {
      for (final d in days) {
        totalPossible += m.schedule.length;
        totalTaken += m.takenCountOn(d);
      }
    }
    expect(((totalTaken / totalPossible) * 100).round(), 95);

    await tester.pumpWidget(
      BlocProvider<SettingsCubit>.value(
        value: sl<SettingsCubit>(),
        child: MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: const [Locale('en'), Locale('ar')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: buildTheme(),
          home: const MedicinesPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final listViewFinder = find.byType(ListView);
    final addBtnRect = tester.getRect(find.text('إضافة دواء'));
    final listRect = tester.getRect(listViewFinder);
    // Pinned Add medicine button sits strictly below the scrollable ListView.
    expect(addBtnRect.top, greaterThanOrEqualTo(listRect.bottom));
  });

  testWidgets('All main screens render in EN/AR and normal/high-contrast modes',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await sl.reset();
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    sl
      ..registerSingleton<SharedPreferences>(prefs)
      ..registerSingleton<SettingsCubit>(SettingsCubit(prefs))
      ..registerSingleton<NotificationService>(NotificationService())
      ..registerSingleton<TtsService>(TtsService())
      ..registerSingleton<AudioService>(AudioService())
      ..registerLazySingleton<OcrService>(() => OcrService())
      ..registerLazySingleton<MedicineRepository>(() => MedicineRepository(sl()))
      ..registerLazySingleton<ContactRepository>(() => ContactRepository(sl()))
      ..registerFactory<ReaderCubit>(() => ReaderCubit(sl(), sl()))
      ..registerFactory<MedicinesCubit>(() => MedicinesCubit(sl(), sl()));

    for (final lang in ['en', 'ar']) {
      await sl<SettingsCubit>().setLanguage(lang);
      for (final hc in [false, true]) {
        await sl<SettingsCubit>().setHighContrast(hc);
        final theme = buildTheme(highContrast: hc);
        final pages = <Widget>[
          const HomePage(),
          const ReaderPage(),
          const MedicinesPage(),
          const AddMedicinePage(),
          const ContactPage(),
          const SettingsPage(),
          BlocProvider(
            create: (_) => sl<MedicinesCubit>(),
            child: const WeeklyLogPage(),
          ),
        ];
        for (final page in pages) {
          await tester.pumpWidget(
            BlocProvider<SettingsCubit>.value(
              value: sl<SettingsCubit>(),
              child: MaterialApp(
                locale: Locale(lang),
                supportedLocales: const [Locale('en'), Locale('ar')],
                localizationsDelegates: const [
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                theme: theme,
                home: page,
              ),
            ),
          );
          await tester.pump();
          expect(tester.takeException(), isNull);
        }
      }
    }
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/injection.dart';
import 'core/settings/settings_cubit.dart';
import 'core/theme.dart';
import 'features/home/home_page.dart';

class SanadApp extends StatelessWidget {
  const SanadApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SettingsCubit>.value(
      value: sl<SettingsCubit>(),
      child: BlocBuilder<SettingsCubit, AppSettings>(
        builder: (context, settings) {
          return MaterialApp(
            title: settings.isArabic ? 'سند' : 'Sanad',
            debugShowCheckedModeBanner: false,
            locale: Locale(settings.languageCode),
            supportedLocales: const [Locale('en'), Locale('ar')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: buildTheme(highContrast: settings.highContrast),
            builder: (context, child) {
              final mq = MediaQuery.of(context);
              final scaled = mq.textScaler.scale(1.0) * settings.textScale;
              return MediaQuery(
                data: mq.copyWith(
                  textScaler: TextScaler.linear(scaled.clamp(0.85, 1.8)),
                ),
                child: child ?? const SizedBox.shrink(),
              );
            },
            home: const HomePage(),
          );
        },
      ),
    );
  }
}

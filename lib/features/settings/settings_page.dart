import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/injection.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/settings/settings_cubit.dart';
import '../contact/presentation/contact_page.dart';
import '../medicines/data/demo_data_service.dart';
import '../reader/data/tts_service.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final s = AppStrings.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(s.settings)),
      body: SafeArea(
        child: BlocBuilder<SettingsCubit, AppSettings>(
          builder: (context, settings) {
            final cubit = context.read<SettingsCubit>();
            final scaleLabel = settings.textScale <= 1.05
                ? s.sizeNormal
                : (settings.textScale <= 1.25 ? s.sizeLarge : s.sizeHuge);

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.language_rounded, color: cs.primary),
                            const SizedBox(width: 10),
                            Text(
                              s.language,
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            for (final opt in const [
                              (code: 'ar', label: 'العربية'),
                              (code: 'en', label: 'English'),
                            ])
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 4),
                                  child: settings.languageCode == opt.code
                                      ? FilledButton(
                                          style: FilledButton.styleFrom(
                                            minimumSize: const Size(0, 52),
                                          ),
                                          onPressed: () async {
                                            await cubit.setLanguage(opt.code);
                                            if (sl.isRegistered<TtsService>()) {
                                              await sl<TtsService>()
                                                  .setLanguage(opt.code);
                                            }
                                          },
                                          child: Text(opt.label),
                                        )
                                      : OutlinedButton(
                                          style: OutlinedButton.styleFrom(
                                            minimumSize: const Size(0, 52),
                                          ),
                                          onPressed: () async {
                                            await cubit.setLanguage(opt.code);
                                            if (sl.isRegistered<TtsService>()) {
                                              await sl<TtsService>()
                                                  .setLanguage(opt.code);
                                            }
                                          },
                                          child: Text(opt.label),
                                        ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),
                    leading: CircleAvatar(
                      radius: 26,
                      backgroundColor: cs.primaryContainer,
                      child: Icon(
                        Icons.contacts_rounded,
                        color: cs.onPrimaryContainer,
                        size: 28,
                      ),
                    ),
                    title: Text(
                      s.familyContactsMenu,
                      style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                    ),
                    subtitle: Text(
                      s.familyContactsMenuSub,
                      style: const TextStyle(fontSize: 15),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded, size: 28),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ContactPage()),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.format_size_rounded, color: cs.primary),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                s.textSize,
                                style: const TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: cs.primaryContainer,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                scaleLabel,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: cs.onPrimaryContainer,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            for (final opt in [
                              (label: s.sizeNormal, value: 1.0),
                              (label: s.sizeLarge, value: 1.18),
                              (label: s.sizeHuge, value: 1.35),
                            ])
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 4),
                                  child: (settings.textScale - opt.value).abs() < 0.08
                                      ? FilledButton(
                                          style: FilledButton.styleFrom(
                                            minimumSize: const Size(0, 50),
                                            padding: const EdgeInsets.symmetric(horizontal: 6),
                                          ),
                                          onPressed: () => cubit.setTextScale(opt.value),
                                          child: Text(
                                            opt.label,
                                            style: const TextStyle(fontSize: 16),
                                          ),
                                        )
                                      : OutlinedButton(
                                          style: OutlinedButton.styleFrom(
                                            minimumSize: const Size(0, 50),
                                            padding: const EdgeInsets.symmetric(horizontal: 6),
                                          ),
                                          onPressed: () => cubit.setTextScale(opt.value),
                                          child: Text(
                                            opt.label,
                                            style: const TextStyle(fontSize: 16),
                                          ),
                                        ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 8,
                        ),
                        secondary: Icon(Icons.contrast_rounded, color: cs.primary, size: 28),
                        title: Text(
                          s.highContrastMode,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                        ),
                        subtitle: Text(
                          s.highContrastSub,
                          style: const TextStyle(fontSize: 15),
                        ),
                        value: settings.highContrast,
                        onChanged: cubit.setHighContrast,
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 8,
                        ),
                        secondary: Icon(Icons.record_voice_over_rounded, color: cs.primary, size: 28),
                        title: Text(
                          s.speakButtons,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                        ),
                        subtitle: Text(
                          s.speakButtonsSub,
                          style: const TextStyle(fontSize: 15),
                        ),
                        value: settings.speakOnLongPress,
                        onChanged: (v) async {
                          await cubit.setSpeakOnLongPress(v);
                          if (v && sl.isRegistered<TtsService>()) {
                            sl<TtsService>().speak(s.speakEnabledAnnouncement);
                          }
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),
                    leading: CircleAvatar(
                      radius: 24,
                      backgroundColor: cs.primaryContainer,
                      child: Icon(
                        Icons.auto_awesome_rounded,
                        color: cs.onPrimaryContainer,
                        size: 24,
                      ),
                    ),
                    title: Text(
                      s.loadDemoData,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    subtitle: Text(
                      s.loadDemoDataSub,
                      style: const TextStyle(fontSize: 14),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded, size: 28),
                    onTap: () async {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: Text(s.loadDemoConfirmQ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: Text(
                                s.cancel,
                                style: const TextStyle(fontSize: 18),
                              ),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(88, 48),
                              ),
                              child: Text(s.loadDemoConfirmBtn),
                            ),
                          ],
                        ),
                      );
                      if (ok != true || !context.mounted) return;
                      await DemoDataService.loadDemoData();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(s.demoDataLoaded)),
                        );
                      }
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

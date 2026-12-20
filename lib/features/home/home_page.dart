import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/injection.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/settings/settings_cubit.dart';
import '../../core/theme.dart';
import '../../core/widgets/big_button.dart';
import '../../core/widgets/speakable.dart';
import '../contact/data/contact_repository.dart';
import '../contact/presentation/contact_page.dart';
import '../contact/presentation/sos_sheet.dart';
import '../magnifier/magnifier_page.dart';
import '../medicines/data/medicine_repository.dart';
import '../medicines/domain/medicine.dart';
import '../medicines/presentation/medicines_page.dart';
import '../reader/presentation/reader_page.dart';
import '../settings/settings_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _contacts = sl<ContactRepository>();
  final _medicines = sl<MedicineRepository>();
  List<Medicine> _items = const [];

  @override
  void initState() {
    super.initState();
    _loadMedicines();
  }

  Future<void> _loadMedicines() async {
    final items = await _medicines.getAll();
    if (mounted) setState(() => _items = items);
  }

  Future<void> _open(Widget page) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
    await _loadMedicines();
  }

  Future<void> _callFamily() async {
    final s = AppStrings.of(context);
    final all = _contacts.getAll();
    if (all.isEmpty || all.length > 1) {
      await _open(const ContactPage());
      return;
    }
    final primary = all.first;
    var opened = false;
    try {
      opened = await launchUrl(
        Uri(scheme: 'tel', path: primary.number),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {}
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.couldNotOpenPhone)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final cs = Theme.of(context).colorScheme;
    final hc = context.select<SettingsCubit, bool>((c) => c.state.highContrast);
    final contacts = _contacts.getAll();
    final primary = _contacts.primary;
    final now = DateTime.now();
    final totalDoses = _items.fold<int>(0, (sum, m) => sum + m.schedule.length);
    final takenDoses = _items.fold<int>(0, (sum, m) => sum + m.takenCountOn(now));
    final nextInfo = _findNextDose(now);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: hc ? AppColors.hcYellow : AppColors.primary,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      Icons.volunteer_activism_rounded,
                      color: hc ? Colors.black : Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    s.appName,
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w900,
                      color: cs.onSurface,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const Spacer(),
                  Speakable(
                    label: s.sosHint,
                    child: FilledButton.icon(
                      onPressed: () => showSosSheet(context),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.call,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 44),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.emergency_rounded, size: 20),
                      label: Text(
                        s.sos,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Speakable(
                    label: s.settings,
                    child: Semantics(
                      button: true,
                      label: s.settings,
                      child: Material(
                        color: cs.surface,
                        shape: CircleBorder(
                          side: BorderSide(
                            color: hc ? AppColors.hcYellow : AppColors.border,
                            width: hc ? 2 : 1,
                          ),
                        ),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => _open(const SettingsPage()),
                          child: SizedBox(
                            width: 44,
                            height: 44,
                            child: Icon(
                              Icons.settings_rounded,
                              color: hc ? AppColors.hcYellow : cs.onSurface,
                              size: 24,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                s.dateLabel(now),
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: cs.primary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                s.greeting(now.hour),
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  color: hc ? AppColors.hcYellow : cs.onSurface,
                  letterSpacing: -0.6,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                s.howCanIHelp,
                style: TextStyle(
                  fontSize: 18,
                  color: cs.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 14),
              _StatusCard(
                total: totalDoses,
                taken: takenDoses,
                nextName: nextInfo?.$1.name,
                nextTime: nextInfo?.$2.formatLabel(isArabic: s.isAr),
                lowStockCount: _items.where((m) => m.isLowStock).length,
                onTap: () => _open(const MedicinesPage()),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: GridView.count(
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 0.9,
                  children: [
                    BigButton(
                      icon: Icons.record_voice_over_rounded,
                      label: s.readToMe,
                      subtitle: s.readToMeSub,
                      color: AppColors.reader,
                      darkColor: AppColors.readerDark,
                      onTap: () => _open(const ReaderPage()),
                    ),
                    BigButton(
                      icon: Icons.zoom_in_rounded,
                      label: s.magnifier,
                      subtitle: s.magnifierSub,
                      color: AppColors.magnifier,
                      darkColor: AppColors.magnifierDark,
                      onTap: () => _open(const MagnifierPage()),
                    ),
                    BigButton(
                      icon: Icons.medication_rounded,
                      label: s.myMedicines,
                      subtitle: _items.isEmpty
                          ? s.addReminders
                          : s.dosesCount(takenDoses, totalDoses),
                      color: AppColors.medicines,
                      darkColor: AppColors.medicinesDark,
                      onTap: () => _open(const MedicinesPage()),
                    ),
                    BigButton(
                      icon: Icons.call_rounded,
                      label: s.callFamilyLabel(contacts.length, primary?.name),
                      subtitle: s.callFamilySub(contacts.length),
                      color: AppColors.call,
                      darkColor: AppColors.callDark,
                      onTap: _callFamily,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  (Medicine, MedicineTime)? _findNextDose(DateTime now) {
    final candidates = <(Medicine, MedicineTime)>[];
    for (final m in _items) {
      final d = m.nextUntakenDose(now);
      if (d != null) candidates.add((m, d));
    }
    if (candidates.isEmpty) return null;
    final nowMins = now.hour * 60 + now.minute;
    candidates.sort((a, b) => a.$2.minutesOfDay.compareTo(b.$2.minutesOfDay));
    for (final pair in candidates) {
      if (pair.$2.minutesOfDay >= nowMins) return pair;
    }
    return candidates.first;
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.total,
    required this.taken,
    required this.nextName,
    required this.nextTime,
    required this.lowStockCount,
    required this.onTap,
  });

  final int total;
  final int taken;
  final String? nextName;
  final String? nextTime;
  final int lowStockCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final cs = Theme.of(context).colorScheme;
    final hc = context.select<SettingsCubit, bool>((c) => c.state.highContrast);
    final allDone = total > 0 && taken == total;

    final icon = total == 0
        ? Icons.add_alarm_rounded
        : (allDone
            ? Icons.check_circle_rounded
            : Icons.notifications_active_rounded);

    final title = total == 0
        ? s.noRemindersYet
        : (allDone ? s.allDosesTaken : s.nextMedicine(nextName!));
    final baseSub = total == 0
        ? s.addFirstMedicineHint
        : (allDone
            ? s.completedOf(taken, total)
            : s.nextSub(nextTime!, taken, total));
    final subtitle =
        lowStockCount > 0 ? '$baseSub${s.lowStockSuffix(lowStockCount)}' : baseSub;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: hc
                      ? AppColors.hcYellow
                      : (total == 0
                          ? AppColors.primarySoft
                          : (allDone
                              ? AppColors.medicinesSoft
                              : AppColors.amberSoft)),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  icon,
                  color: hc
                      ? Colors.black
                      : (total == 0
                          ? AppColors.primary
                          : (allDone ? AppColors.medicines : AppColors.amber)),
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: hc ? AppColors.hcYellow : cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: cs.onSurfaceVariant,
                size: 26,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/theme.dart';
import '../domain/medicine.dart';
import 'medicines_cubit.dart';

class WeeklyLogPage extends StatelessWidget {
  const WeeklyLogPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final cs = Theme.of(context).colorScheme;
    final today = DateTime.now();
    final days = List.generate(
      7,
      (i) => DateTime(today.year, today.month, today.day)
          .subtract(Duration(days: 6 - i)),
    );
    final shortDays = s.shortWeekdays;

    return Scaffold(
      appBar: AppBar(title: Text(s.weeklyLog)),
      body: SafeArea(
        child: BlocBuilder<MedicinesCubit, MedicinesState>(
          builder: (context, state) {
            final cubit = context.read<MedicinesCubit>();
            final items = state.items;

            var totalPossible = 0;
            var totalTaken = 0;
            for (final m in items) {
              for (final d in days) {
                totalPossible += m.schedule.length;
                totalTaken += m.takenCountOn(d);
              }
            }
            final pct = totalPossible == 0
                ? 0
                : ((totalTaken / totalPossible) * 100).round();

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.medicines, AppColors.medicinesDark],
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.last7Days,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$pct%',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 38,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              s.dosesOfTotal(totalTaken, totalPossible),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.analytics_rounded,
                        color: Colors.white30,
                        size: 62,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: items.isEmpty
                        ? null
                        : () {
                            final report = cubit.buildWeeklyReport(isArabic: s.isAr);
                            SharePlus.instance.share(
                              ShareParams(
                                text: report,
                                subject: s.weeklyLog,
                              ),
                            );
                          },
                    icon: const Icon(Icons.share_rounded, size: 26),
                    label: Text(s.shareReport),
                  ),
                ),
                const SizedBox(height: 20),
                if (items.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        s.weeklyEmpty,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                  )
                else
                  for (final m in items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      m.name,
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  if (m.remainingPills != null)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: m.isLowStock
                                            ? AppColors.amberSoft
                                            : cs.primaryContainer,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        s.leftBadge(m.remainingPills!),
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w800,
                                          color: m.isLowStock
                                              ? AppColors.amber
                                              : cs.onPrimaryContainer,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                m.formatTimeLabel(isArabic: s.isAr),
                                style: TextStyle(
                                  fontSize: 14,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  for (final d in days)
                                    _DayBadge(
                                      letter: shortDays[d.weekday - 1],
                                      dayNum: d.day,
                                      taken: m.takenCountOn(d),
                                      total: m.schedule.length,
                                      isToday: Medicine.dayKey(d) ==
                                          Medicine.dayKey(today),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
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

class _DayBadge extends StatelessWidget {
  const _DayBadge({
    required this.letter,
    required this.dayNum,
    required this.taken,
    required this.total,
    required this.isToday,
  });

  final String letter;
  final int dayNum;
  final int taken;
  final int total;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final full = total > 0 && taken >= total;
    final partial = taken > 0 && taken < total;
    final cs = Theme.of(context).colorScheme;

    final bg = full
        ? AppColors.medicines
        : (partial ? AppColors.amberSoft : cs.surfaceContainerHighest);
    final fg = full
        ? Colors.white
        : (partial ? AppColors.amber : cs.onSurfaceVariant);

    return Column(
      children: [
        Text(
          letter,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isToday ? FontWeight.w900 : FontWeight.w600,
            color: isToday ? cs.primary : cs.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: bg,
            shape: BoxShape.circle,
            border: isToday ? Border.all(color: cs.primary, width: 2) : null,
          ),
          child: Center(
            child: full
                ? const Icon(Icons.check_rounded, color: Colors.white, size: 22)
                : Text(
                    partial ? '$taken/$total' : '$dayNum',
                    style: TextStyle(
                      fontSize: partial ? 11 : 13,
                      fontWeight: FontWeight.w800,
                      color: fg,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

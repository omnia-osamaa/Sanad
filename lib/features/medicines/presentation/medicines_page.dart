import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/injection.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme.dart';
import '../data/audio_service.dart';
import '../domain/medicine.dart';
import 'add_medicine_page.dart';
import 'medicines_cubit.dart';
import 'weekly_log_page.dart';

class MedicinesPage extends StatelessWidget {
  const MedicinesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<MedicinesCubit>()..load(),
      child: const _MedicinesView(),
    );
  }
}

class _MedicinesView extends StatelessWidget {
  const _MedicinesView();

  void _openAdd(BuildContext context, [Medicine? existing]) {
    final cubit = context.read<MedicinesCubit>();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: AddMedicinePage(existing: existing),
        ),
      ),
    );
  }

  void _openLog(BuildContext context) {
    final cubit = context.read<MedicinesCubit>();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: const WeeklyLogPage(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.myMedicines),
        actions: [
          IconButton(
            tooltip: s.weeklyLog,
            icon: const Icon(Icons.bar_chart_rounded, size: 30),
            onPressed: () => _openLog(context),
          ),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<MedicinesCubit, MedicinesState>(
          builder: (context, state) {
            if (state.loading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.items.isEmpty) {
              return Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(28),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 96,
                                  height: 96,
                                  decoration: const BoxDecoration(
                                    color: AppColors.medicinesSoft,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.medication_rounded,
                                    size: 48,
                                    color: AppColors.medicines,
                                  ),
                                ),
                                const SizedBox(height: 22),
                                Text(
                                  s.noMedicinesYet,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  s.noMedicinesSub,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 17,
                                    height: 1.45,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => _openAdd(context),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.medicines,
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.add_rounded, size: 28),
                        label: Text(s.addMedicine),
                      ),
                    ),
                  ],
                ),
              );
            }

            final now = DateTime.now();
            final totalDoses =
                state.items.fold<int>(0, (sum, m) => sum + m.schedule.length);
            final takenDoses =
                state.items.fold<int>(0, (sum, m) => sum + m.takenCountOn(now));

            return Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                    children: [
                      _ProgressBanner(
                        taken: takenDoses,
                        total: totalDoses,
                        onTapLog: () => _openLog(context),
                      ),
                      const SizedBox(height: 16),
                      for (final m in state.items)
                        _MedicineCard(
                          medicine: m,
                          onEdit: () => _openAdd(context, m),
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    border: Border(
                      top: BorderSide(
                        color: cs.outlineVariant,
                        width: 1,
                      ),
                    ),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => _openAdd(context),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.medicines,
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.add_rounded, size: 28),
                      label: Text(s.addMedicine),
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

class _ProgressBanner extends StatelessWidget {
  const _ProgressBanner({
    required this.taken,
    required this.total,
    required this.onTapLog,
  });

  final int taken;
  final int total;
  final VoidCallback onTapLog;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final ratio = total == 0 ? 0.0 : taken / total;
    final allDone = total > 0 && taken == total;
    return Material(
      borderRadius: BorderRadius.circular(22),
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTapLog,
        child: Ink(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: allDone
                  ? [AppColors.medicines, AppColors.medicinesDark]
                  : [AppColors.primary, AppColors.readerDark],
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    allDone ? Icons.verified_rounded : Icons.today_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      allDone ? s.allDosesTaken : s.todayDoses,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text(
                    '$taken / $total',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: ratio,
                  minHeight: 10,
                  backgroundColor: Colors.white24,
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                s.tapToViewLog,
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MedicineCard extends StatelessWidget {
  const _MedicineCard({required this.medicine, required this.onEdit});

  final Medicine medicine;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final cubit = context.read<MedicinesCubit>();
    final cs = Theme.of(context).colorScheme;
    final now = DateTime.now();
    final doses = medicine.schedule;
    final allTaken = medicine.takenOn(now);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Photo(path: medicine.photoPath),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          medicine.name,
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (medicine.note.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            medicine.note,
                            style: TextStyle(
                              fontSize: 15,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                        if (medicine.remainingPills != null) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: medicine.isLowStock
                                  ? AppColors.amberSoft
                                  : cs.primaryContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  medicine.isLowStock
                                      ? Icons.warning_amber_rounded
                                      : Icons.inventory_2_outlined,
                                  size: 16,
                                  color: medicine.isLowStock
                                      ? AppColors.amber
                                      : cs.onPrimaryContainer,
                                ),
                                const SizedBox(width: 5),
                                Flexible(
                                  child: Text(
                                    medicine.isLowStock
                                        ? s.lowStockLeft(medicine.remainingPills!)
                                        : s.pillsLeft(medicine.remainingPills!),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: medicine.isLowStock
                                          ? AppColors.amber
                                          : cs.onPrimaryContainer,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert_rounded),
                    onSelected: (v) {
                      if (v == 'edit') onEdit();
                      if (v == 'delete') _confirmDelete(context, cubit);
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(value: 'edit', child: Text(s.edit)),
                      PopupMenuItem(value: 'delete', child: Text(s.delete)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final dose in doses)
                    FilterChip(
                      selected: medicine.isDoseTaken(now, dose),
                      onSelected: (_) => cubit.toggleDose(medicine, dose),
                      avatar: Icon(
                        medicine.isDoseTaken(now, dose)
                            ? Icons.check_circle_rounded
                            : Icons.access_time_rounded,
                        size: 18,
                      ),
                      label: Text(
                        dose.formatLabel(isArabic: s.isAr),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      selectedColor: AppColors.medicinesSoft,
                      checkmarkColor: AppColors.medicinesDark,
                      showCheckmark: false,
                    ),
                ],
              ),
              if (medicine.voicePath != null) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final ok =
                          await sl<AudioService>().play(medicine.voicePath!);
                      if (!ok && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(s.couldNotPlayMsg)),
                        );
                      }
                    },
                    icon: const Icon(Icons.volume_up_rounded, size: 24),
                    label: Text(s.playMessage),
                  ),
                ),
              ],
              const SizedBox(height: 10),
              if (allTaken)
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: null,
                    style: FilledButton.styleFrom(
                      disabledBackgroundColor: AppColors.medicinesSoft,
                      disabledForegroundColor: AppColors.medicinesDark,
                    ),
                    icon: const Icon(Icons.check_circle_rounded, size: 26),
                    label: Text(s.allTakenToday),
                  ),
                )
              else
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: FilledButton.icon(
                        onPressed: () => cubit.markTaken(medicine),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.medicines,
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.check_rounded, size: 24),
                        label: Text(doses.length > 1 ? s.markAll : s.iTookIt),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          await cubit.snooze(medicine);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(s.snoozeScheduled(medicine.name)),
                              ),
                            );
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                        icon: const Icon(Icons.snooze_rounded, size: 22),
                        label: Text(s.snooze15m),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, MedicinesCubit cubit) async {
    final s = AppStrings.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.deleteMedicineQ),
        content: Text(medicine.name, style: const TextStyle(fontSize: 18)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s.cancel, style: const TextStyle(fontSize: 18)),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.call,
              foregroundColor: Colors.white,
              minimumSize: const Size(88, 48),
            ),
            child: Text(s.delete),
          ),
        ],
      ),
    );
    if (ok == true) await cubit.remove(medicine);
  }
}

class _Photo extends StatelessWidget {
  const _Photo({required this.path});

  final String? path;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final placeholder = Container(
      width: 78,
      height: 78,
      decoration: BoxDecoration(
        color: AppColors.medicinesSoft,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Icon(
        Icons.medication_rounded,
        size: 40,
        color: AppColors.medicines,
      ),
    );
    if (path == null) return placeholder;

    return GestureDetector(
      onTap: () => showDialog<void>(
        context: context,
        builder: (ctx) => Dialog(
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              InteractiveViewer(
                child: Image.file(
                  File(path!),
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => SizedBox(
                    height: 220,
                    child: Center(child: placeholder),
                  ),
                ),
              ),
              PositionedDirectional(
                top: 8,
                end: 8,
                child: IconButton.filledTonal(
                  tooltip: s.close,
                  onPressed: () => Navigator.of(ctx).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ),
            ],
          ),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Image.file(
          File(path!),
          width: 78,
          height: 78,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => placeholder,
        ),
      ),
    );
  }
}

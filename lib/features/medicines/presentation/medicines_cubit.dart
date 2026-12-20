import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/medicine_repository.dart';
import '../data/notification_service.dart';
import '../domain/medicine.dart';

class MedicinesState extends Equatable {
  const MedicinesState({this.loading = true, this.items = const []});

  final bool loading;
  final List<Medicine> items;

  @override
  List<Object?> get props => [loading, items];
}

class MedicinesCubit extends Cubit<MedicinesState> {
  MedicinesCubit(this._repo, this._notifications)
      : super(const MedicinesState());

  final MedicineRepository _repo;
  final NotificationService _notifications;

  Future<void> load() async {
    final items = await _repo.getAll();
    if (!isClosed) emit(MedicinesState(loading: false, items: items));
  }

  Future<void> add({
    required String name,
    required String note,
    required List<MedicineTime> times,
    String? photoPath,
    String? voicePath,
    int? remainingPills,
    int lowStockThreshold = 5,
  }) async {
    final sorted = [...times]..sort((a, b) => a.minutesOfDay.compareTo(b.minutesOfDay));
    final first = sorted.first;
    final medicine = Medicine(
      id: DateTime.now().millisecondsSinceEpoch % 100000000,
      name: name,
      note: note,
      hour: first.hour,
      minute: first.minute,
      times: sorted,
      photoPath: photoPath,
      voicePath: voicePath,
      remainingPills: remainingPills,
      lowStockThreshold: lowStockThreshold,
    );
    await _repo.add(medicine);
    await _notifications.requestPermission();
    await _notifications.scheduleDaily(medicine);
    await load();
  }

  Future<void> update(Medicine updated) async {
    await _repo.update(updated);
    await _notifications.requestPermission();
    await _notifications.scheduleDaily(updated);
    await load();
  }

  Future<void> remove(Medicine medicine) async {
    await _notifications.cancelAllFor(medicine);
    await _repo.delete(medicine.id);
    await load();
  }

  Future<void> toggleDose(Medicine medicine, MedicineTime dose) async {
    final now = DateTime.now();
    final isCurrentlyTaken = medicine.isDoseTaken(now, dose);
    await _repo.markDoseTaken(
      medicine.id,
      dose,
      now,
      taken: !isCurrentlyTaken,
    );
    if (!isCurrentlyTaken) {
      await _notifications.cancelSnooze(medicine);
    }
    await load();
  }

  Future<void> markTaken(Medicine medicine) async {
    await _repo.markTaken(medicine.id, DateTime.now());
    await _notifications.cancelSnooze(medicine);
    await load();
  }

  Future<void> snooze(Medicine medicine) async {
    await _notifications.requestPermission();
    await _notifications.scheduleSnooze(medicine);
  }

  String buildWeeklyReport({bool isArabic = false}) {
    final today = DateTime.now();
    final days = List.generate(
      7,
      (i) => DateTime(today.year, today.month, today.day)
          .subtract(Duration(days: 6 - i)),
    );
    final buf = StringBuffer()
      ..writeln(
        isArabic
            ? 'سند - التقرير الأسبوعي للأدوية'
            : 'Sanad - Weekly Medicine Report',
      )
      ..writeln(
        isArabic
            ? 'الفترة: من ${Medicine.dayKey(days.first)} إلى ${Medicine.dayKey(days.last)}'
            : 'Period: ${Medicine.dayKey(days.first)} to ${Medicine.dayKey(days.last)}',
      )
      ..writeln();

    if (state.items.isEmpty) {
      buf.writeln(isArabic ? 'لا توجد أدوية مسجّلة.' : 'No medicines tracked.');
      return buf.toString();
    }

    for (final m in state.items) {
      final totalPerDay = m.schedule.length;
      final totalPossible = totalPerDay * 7;
      var totalTaken = 0;
      for (final d in days) {
        totalTaken += m.takenCountOn(d);
      }
      final pct =
          totalPossible == 0 ? 0 : ((totalTaken / totalPossible) * 100).round();
      buf.writeln('${m.name} (${m.formatTimeLabel(isArabic: isArabic)})');
      buf.writeln(
        isArabic
            ? '  الالتزام: $totalTaken / $totalPossible جرعة ($pct%)'
            : '  Adherence: $totalTaken / $totalPossible doses ($pct%)',
      );
      if (m.remainingPills != null) {
        final stock = m.isLowStock
            ? (isArabic ? ' (قارب على النفاد)' : ' (LOW STOCK)')
            : '';
        buf.writeln(
          isArabic
              ? '  المتبقي: ${m.remainingPills} حبة$stock'
              : '  Remaining pills: ${m.remainingPills}$stock',
        );
      }
      final statuses = days.map((d) {
        final taken = m.takenCountOn(d);
        final mark = taken == totalPerDay ? '✓' : (taken > 0 ? '◐' : '×');
        return '${d.day}/${d.month}:$mark';
      }).join('  ');
      buf.writeln(isArabic ? '  الأيام: $statuses' : '  Days: $statuses');
      buf.writeln();
    }
    return buf.toString().trim();
  }
}

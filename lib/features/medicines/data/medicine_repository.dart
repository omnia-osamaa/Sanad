import 'dart:convert';
import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/medicine.dart';

/// Stores medicines as JSON in local storage (works fully offline).
class MedicineRepository {
  MedicineRepository(this._prefs);

  final SharedPreferences _prefs;
  static const String _key = 'medicines_v1';

  Future<List<Medicine>> getAll() async {
    final raw = _prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    final list = (jsonDecode(raw) as List)
        .map((e) => Medicine.fromJson(e as Map<String, dynamic>))
        .toList();
    list.sort((a, b) {
      final at = a.schedule.first.minutesOfDay;
      final bt = b.schedule.first.minutesOfDay;
      return at.compareTo(bt);
    });
    return list;
  }

  Future<void> _save(List<Medicine> items) {
    return _prefs.setString(
      _key,
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> add(Medicine medicine) async {
    final items = await getAll();
    await _save([...items, medicine]);
  }

  Future<void> update(Medicine updated) async {
    final items = await getAll();
    final next = <Medicine>[];
    for (final m in items) {
      if (m.id == updated.id) {
        if (m.photoPath != null && m.photoPath != updated.photoPath) {
          await _deleteFile(m.photoPath);
        }
        if (m.voicePath != null && m.voicePath != updated.voicePath) {
          await _deleteFile(m.voicePath);
        }
        next.add(updated);
      } else {
        next.add(m);
      }
    }
    await _save(next);
  }

  Future<void> markDoseTaken(
    int id,
    MedicineTime dose,
    DateTime day, {
    bool taken = true,
  }) async {
    final items = await getAll();
    final dKey = Medicine.dayKey(day);
    final updated = items.map((m) {
      if (m.id != id) return m;
      final history = Map<String, List<String>>.from(
        m.takenHistory.map((k, v) => MapEntry(k, List<String>.from(v))),
      );
      final dayList = List<String>.from(history[dKey] ?? []);
      final wasTaken = dayList.contains(dose.key);

      if (taken && !wasTaken) {
        dayList.add(dose.key);
      } else if (!taken && wasTaken) {
        dayList.remove(dose.key);
      }
      history[dKey] = dayList;

      // Prune history older than 30 days to keep storage tidy.
      final cutoff = Medicine.dayKey(day.subtract(const Duration(days: 30)));
      history.removeWhere((k, _) => k.compareTo(cutoff) < 0);

      var pills = m.remainingPills;
      if (pills != null) {
        if (taken && !wasTaken && pills > 0) pills -= 1;
        if (!taken && wasTaken) pills += 1;
      }

      final allTaken = m.schedule.every((d) => dayList.contains(d.key));
      return m.copyWith(
        takenHistory: history,
        lastTaken: allTaken ? dKey : m.lastTaken,
        remainingPills: pills,
      );
    }).toList();
    await _save(updated);
  }

  Future<void> markTaken(int id, DateTime day) async {
    final items = await getAll();
    final target = items.where((m) => m.id == id).firstOrNull;
    if (target == null) return;
    for (final dose in target.schedule) {
      await markDoseTaken(id, dose, day, taken: true);
    }
  }

  Future<void> delete(int id) async {
    final items = await getAll();
    for (final m in items.where((m) => m.id == id)) {
      await _deleteFile(m.photoPath);
      await _deleteFile(m.voicePath);
    }
    await _save(items.where((m) => m.id != id).toList());
  }

  Future<void> _deleteFile(String? path) async {
    if (path == null) return;
    try {
      final file = File(path);
      if (await file.exists()) await file.delete();
    } catch (_) {}
  }
}

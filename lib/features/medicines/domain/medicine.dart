import 'package:equatable/equatable.dart';

class MedicineTime extends Equatable {
  const MedicineTime({required this.hour, required this.minute});

  final int hour;
  final int minute;

  String get key =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  int get minutesOfDay => hour * 60 + minute;

  String formatLabel({bool isArabic = false}) {
    final h = hour % 12 == 0 ? 12 : hour % 12;
    final m = minute.toString().padLeft(2, '0');
    final suffix = isArabic ? (hour < 12 ? 'ص' : 'م') : (hour < 12 ? 'AM' : 'PM');
    return '$h:$m $suffix';
  }

  String get label => formatLabel();

  Map<String, dynamic> toJson() => {'hour': hour, 'minute': minute};

  factory MedicineTime.fromJson(Map<String, dynamic> json) => MedicineTime(
        hour: json['hour'] as int,
        minute: json['minute'] as int,
      );

  @override
  List<Object?> get props => [hour, minute];
}

class Medicine extends Equatable {
  const Medicine({
    required this.id,
    required this.name,
    required this.hour,
    required this.minute,
    this.note = '',
    this.photoPath,
    this.voicePath,
    this.lastTaken,
    this.times = const [],
    this.takenHistory = const {},
    this.remainingPills,
    this.lowStockThreshold = 5,
  });

  final int id;
  final String name;
  final String note;

  /// Legacy primary time (kept synced with first item in [schedule]).
  final int hour;
  final int minute;
  final String? photoPath;
  final String? voicePath;

  /// Day key (yyyy-MM-dd) of the last day the medicine was marked as taken.
  final String? lastTaken;

  /// Multiple daily dose times. Falls back to [MedicineTime(hour, minute)] if empty.
  final List<MedicineTime> times;

  /// Map of yyyy-MM-dd -> list of dose time keys (e.g. "08:00") taken that day.
  final Map<String, List<String>> takenHistory;

  /// Optional pill inventory count.
  final int? remainingPills;
  final int lowStockThreshold;

  List<MedicineTime> get schedule {
    final list = times.isNotEmpty
        ? [...times]
        : [MedicineTime(hour: hour, minute: minute)];
    list.sort((a, b) => a.minutesOfDay.compareTo(b.minutesOfDay));
    return list;
  }

  bool get isLowStock =>
      remainingPills != null && remainingPills! <= lowStockThreshold;

  static String dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  bool isDoseTaken(DateTime day, MedicineTime dose) {
    final dKey = dayKey(day);
    final recorded = takenHistory[dKey];
    if (recorded != null) return recorded.contains(dose.key);
    // Backwards compatibility with legacy single `lastTaken` field.
    return times.length <= 1 && lastTaken == dKey;
  }

  int takenCountOn(DateTime day) {
    final doses = schedule;
    return doses.where((d) => isDoseTaken(day, d)).length;
  }

  /// True when all scheduled doses for [day] are marked taken.
  bool takenOn(DateTime day) {
    final doses = schedule;
    return doses.isNotEmpty && doses.every((d) => isDoseTaken(day, d));
  }

  MedicineTime? nextUntakenDose(DateTime now) {
    final doses = schedule;
    final untaken = doses.where((d) => !isDoseTaken(now, d)).toList();
    if (untaken.isEmpty) return null;
    final nowMins = now.hour * 60 + now.minute;
    for (final d in untaken) {
      if (d.minutesOfDay >= nowMins) return d;
    }
    return untaken.first;
  }

  String formatTimeLabel({bool isArabic = false}) {
    final doses = schedule;
    if (doses.length == 1) return doses.first.formatLabel(isArabic: isArabic);
    return doses.map((d) => d.formatLabel(isArabic: isArabic)).join(' • ');
  }

  String get timeLabel => formatTimeLabel();

  /// Deterministic notification ID for a given dose index (0..9).
  int notificationIdForDose(int index) => (id % 100000000) * 10 + (index % 10);

  /// Deterministic snooze notification ID for this medicine.
  int get snoozeNotificationId => 1500000000 + (id % 400000000);

  Medicine copyWith({
    String? name,
    String? note,
    int? hour,
    int? minute,
    String? photoPath,
    bool clearPhoto = false,
    String? voicePath,
    bool clearVoice = false,
    String? lastTaken,
    List<MedicineTime>? times,
    Map<String, List<String>>? takenHistory,
    int? remainingPills,
    bool clearPills = false,
    int? lowStockThreshold,
  }) {
    final nextTimes = times ?? this.times;
    final primaryHour = hour ?? (nextTimes.isNotEmpty ? nextTimes.first.hour : this.hour);
    final primaryMin = minute ?? (nextTimes.isNotEmpty ? nextTimes.first.minute : this.minute);

    return Medicine(
      id: id,
      name: name ?? this.name,
      note: note ?? this.note,
      hour: primaryHour,
      minute: primaryMin,
      photoPath: clearPhoto ? null : (photoPath ?? this.photoPath),
      voicePath: clearVoice ? null : (voicePath ?? this.voicePath),
      lastTaken: lastTaken ?? this.lastTaken,
      times: nextTimes,
      takenHistory: takenHistory ?? this.takenHistory,
      remainingPills: clearPills ? null : (remainingPills ?? this.remainingPills),
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'note': note,
        'hour': hour,
        'minute': minute,
        'photoPath': photoPath,
        'voicePath': voicePath,
        'lastTaken': lastTaken,
        'times': times.map((t) => t.toJson()).toList(),
        'takenHistory': takenHistory,
        'remainingPills': remainingPills,
        'lowStockThreshold': lowStockThreshold,
      };

  factory Medicine.fromJson(Map<String, dynamic> json) {
    final rawTimes = json['times'] as List?;
    final parsedTimes = rawTimes == null
        ? const <MedicineTime>[]
        : rawTimes
            .map((e) => MedicineTime.fromJson(e as Map<String, dynamic>))
            .toList();

    final rawHistory = json['takenHistory'] as Map<String, dynamic>?;
    final parsedHistory = <String, List<String>>{};
    if (rawHistory != null) {
      rawHistory.forEach((k, v) {
        parsedHistory[k] = (v as List).map((e) => e.toString()).toList();
      });
    }

    final legacyTaken = json['lastTaken'] as String?;
    final hour = json['hour'] as int;
    final minute = json['minute'] as int;
    if (legacyTaken != null &&
        parsedHistory[legacyTaken] == null &&
        parsedTimes.length <= 1) {
      parsedHistory[legacyTaken] = [MedicineTime(hour: hour, minute: minute).key];
    }

    return Medicine(
      id: json['id'] as int,
      name: json['name'] as String,
      note: (json['note'] as String?) ?? '',
      hour: hour,
      minute: minute,
      photoPath: json['photoPath'] as String?,
      voicePath: json['voicePath'] as String?,
      lastTaken: legacyTaken,
      times: parsedTimes,
      takenHistory: parsedHistory,
      remainingPills: json['remainingPills'] as int?,
      lowStockThreshold: (json['lowStockThreshold'] as int?) ?? 5,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        note,
        hour,
        minute,
        photoPath,
        voicePath,
        lastTaken,
        times,
        takenHistory,
        remainingPills,
        lowStockThreshold,
      ];
}

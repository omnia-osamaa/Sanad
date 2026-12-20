import '../../../core/injection.dart';
import '../../contact/data/contact_repository.dart';
import '../../contact/domain/family_contact.dart';
import '../domain/medicine.dart';
import 'medicine_repository.dart';
import 'notification_service.dart';

/// Seeds realistic Egyptian Arabic demo data (95% weekly adherence,
/// sensible times, accurate medicine names) for screenshots and videos.
class DemoDataService {
  const DemoDataService._();

  static Future<void> loadDemoData() async {
    final medRepo = sl<MedicineRepository>();
    final contactRepo = sl<ContactRepository>();
    final notifications = sl<NotificationService>();

    // Clear existing medicines and cancel their scheduled notifications.
    final oldMeds = await medRepo.getAll();
    for (final m in oldMeds) {
      await notifications.cancelAllFor(m);
      await medRepo.delete(m.id);
    }

    // Clear existing contacts.
    for (final c in contactRepo.getAll()) {
      await contactRepo.delete(c.id);
    }

    final now = DateTime.now();
    final days = List.generate(
      7,
      (i) => DateTime(now.year, now.month, now.day)
          .subtract(Duration(days: 6 - i)),
    );

    Map<String, List<String>> historyFor(String timeKey, {int? missDayIndex}) {
      final map = <String, List<String>>{};
      for (var i = 0; i < days.length; i++) {
        if (i == missDayIndex) continue;
        map[Medicine.dayKey(days[i])] = [timeKey];
      }
      return map;
    }

    // 20 of 21 doses taken = 95% adherence (today is 3/3 completed).
    final demoMeds = [
      Medicine(
        id: 1001,
        name: 'Candesartan 8 mg',
        note: 'بعد الإفطار',
        hour: 8,
        minute: 0,
        times: const [MedicineTime(hour: 8, minute: 0)],
        remainingPills: 18,
        lastTaken: Medicine.dayKey(days.last),
        takenHistory: historyFor('08:00'),
      ),
      Medicine(
        id: 1002,
        name: 'Concor 5 mg',
        note: 'مع كوب ماء قبل الإفطار',
        hour: 9,
        minute: 0,
        times: const [MedicineTime(hour: 9, minute: 0)],
        remainingPills: 4, // Highlights low-stock warning cleanly
        lastTaken: Medicine.dayKey(days.last),
        takenHistory: historyFor('09:00'),
      ),
      Medicine(
        id: 1003,
        name: 'Glucophage 500 mg',
        note: 'بعد الغداء',
        hour: 14,
        minute: 0,
        times: const [MedicineTime(hour: 14, minute: 0)],
        remainingPills: 22,
        lastTaken: Medicine.dayKey(days.last),
        takenHistory: historyFor('14:00', missDayIndex: 2),
      ),
    ];

    for (final m in demoMeds) {
      await medRepo.add(m);
      await notifications.scheduleDaily(m);
    }

    final demoContacts = [
      const FamilyContact(
        id: 2001,
        name: 'أحمد',
        number: '01001234567',
        relation: 'ابن',
        isPrimary: true,
      ),
      const FamilyContact(
        id: 2002,
        name: 'سارة',
        number: '01119876543',
        relation: 'ابنة',
      ),
      const FamilyContact(
        id: 2003,
        name: 'د. كريم',
        number: '01223456789',
        relation: 'دكتور',
      ),
    ];

    for (final c in demoContacts) {
      await contactRepo.upsert(c);
    }
  }
}

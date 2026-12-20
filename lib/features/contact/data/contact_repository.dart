import 'dart:convert';
import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/family_contact.dart';

/// Stores multiple family & emergency contacts locally (offline-first).
/// Automatically migrates legacy single-contact keys.
class ContactRepository {
  ContactRepository(this._prefs);

  final SharedPreferences _prefs;

  static const String _listKey = 'contacts_v2';
  static const String _legacyNameKey = 'contact_name';
  static const String _legacyNumberKey = 'contact_number';

  List<FamilyContact> getAll() {
    final raw = _prefs.getString(_listKey);
    if (raw != null && raw.isNotEmpty) {
      final list = (jsonDecode(raw) as List)
          .map((e) => FamilyContact.fromJson(e as Map<String, dynamic>))
          .toList();
      list.sort((a, b) => (b.isPrimary ? 1 : 0).compareTo(a.isPrimary ? 1 : 0));
      return list;
    }

    // Migrate old single-contact storage once if present.
    final legacyNumber = _prefs.getString(_legacyNumberKey) ?? '';
    if (legacyNumber.isNotEmpty) {
      final legacyName = _prefs.getString(_legacyNameKey) ?? '';
      return [
        FamilyContact(
          id: 1,
          name: legacyName.isEmpty ? 'Family' : legacyName,
          number: legacyNumber,
          relation: 'Emergency',
          isPrimary: true,
        ),
      ];
    }
    return [];
  }

  FamilyContact? get primary {
    final all = getAll();
    if (all.isEmpty) return null;
    return all.firstWhere((c) => c.isPrimary, orElse: () => all.first);
  }

  String get name => primary?.name ?? '';
  String get number => primary?.number ?? '';

  Future<void> _saveList(List<FamilyContact> items) async {
    await _prefs.setString(
      _listKey,
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> upsert(FamilyContact contact) async {
    final items = getAll();
    final makePrimary = contact.isPrimary || items.isEmpty;
    final updated = <FamilyContact>[];
    var replaced = false;

    for (final existing in items) {
      if (existing.id == contact.id) {
        updated.add(contact.copyWith(isPrimary: makePrimary));
        replaced = true;
      } else {
        updated.add(makePrimary ? existing.copyWith(isPrimary: false) : existing);
      }
    }
    if (!replaced) {
      updated.add(contact.copyWith(isPrimary: makePrimary));
    }

    // Ensure at least one primary exists if list is non-empty.
    if (updated.isNotEmpty && !updated.any((c) => c.isPrimary)) {
      updated[0] = updated[0].copyWith(isPrimary: true);
    }
    await _saveList(updated);
  }

  Future<void> setPrimary(int id) async {
    final items = getAll();
    final updated = [
      for (final c in items) c.copyWith(isPrimary: c.id == id),
    ];
    await _saveList(updated);
  }

  Future<void> delete(int id) async {
    final items = getAll();
    for (final c in items.where((c) => c.id == id)) {
      if (c.photoPath != null) {
        try {
          final f = File(c.photoPath!);
          if (await f.exists()) await f.delete();
        } catch (_) {}
      }
    }
    final remaining = items.where((c) => c.id != id).toList();
    if (remaining.isNotEmpty && !remaining.any((c) => c.isPrimary)) {
      remaining[0] = remaining[0].copyWith(isPrimary: true);
    }
    await _saveList(remaining);
  }
}

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../core/injection.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme.dart';
import '../data/contact_repository.dart';
import '../data/sos_service.dart';
import '../domain/family_contact.dart';
import 'sos_sheet.dart';

class ContactPage extends StatefulWidget {
  const ContactPage({super.key});

  @override
  State<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> {
  final _repo = sl<ContactRepository>();
  final _sos = SosService();
  List<FamilyContact> _contacts = const [];

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    if (mounted) setState(() => _contacts = _repo.getAll());
  }

  Future<void> _call(FamilyContact c) async {
    final s = AppStrings.of(context);
    final ok = await _sos.call(c.number);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.couldNotOpenPhone)),
      );
    }
  }

  Future<void> _openEditor([FamilyContact? existing]) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _ContactEditorSheet(existing: existing),
    );
    if (saved == true) _reload();
  }

  Future<void> _confirmDelete(FamilyContact c) async {
    final s = AppStrings.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.removeContactQ),
        content: Text(c.name, style: const TextStyle(fontSize: 18)),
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
            child: Text(s.remove),
          ),
        ],
      ),
    );
    if (ok == true) {
      await _repo.delete(c.id);
      _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.familyContactsTitle),
        actions: [
          IconButton(
            tooltip: s.emergencySos,
            icon: const Icon(Icons.emergency_rounded, color: AppColors.call, size: 30),
            onPressed: () => showSosSheet(context),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(),
        icon: const Icon(Icons.person_add_rounded, size: 26),
        label: Text(s.addContact),
      ),
      body: SafeArea(
        child: _contacts.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(20),
                child: Center(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 88,
                            height: 88,
                            decoration: const BoxDecoration(
                              color: Color(0xFFFCEAEA),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.groups_rounded,
                              size: 46,
                              color: AppColors.call,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            s.noContactsYet,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            s.noContactsSub,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              height: 1.4,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 22),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: () => _openEditor(),
                              icon: const Icon(Icons.person_add_rounded),
                              label: Text(s.addFirstContact),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                children: [
                  for (final c in _contacts)
                    _ContactCard(
                      contact: c,
                      onCall: () => _call(c),
                      onEdit: () => _openEditor(c),
                      onDelete: () => _confirmDelete(c),
                      onSetPrimary: () async {
                        await _repo.setPrimary(c.id);
                        _reload();
                      },
                    ),
                ],
              ),
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({
    required this.contact,
    required this.onCall,
    required this.onEdit,
    required this.onDelete,
    required this.onSetPrimary,
  });

  final FamilyContact contact;
  final VoidCallback onCall;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onSetPrimary;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final cs = Theme.of(context).colorScheme;
    final initial = contact.name.trim().isNotEmpty
        ? contact.name.trim()[0].toUpperCase()
        : '?';

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  _Avatar(photoPath: contact.photoPath, initial: initial),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                contact.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            if (contact.isPrimary) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFCEAEA),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  s.sos,
                                  style: const TextStyle(
                                    color: AppColors.call,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (contact.relation.isNotEmpty)
                          Text(
                            contact.relation,
                            style: TextStyle(
                              fontSize: 15,
                              color: cs.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        Text(
                          contact.number,
                          style: TextStyle(
                            fontSize: 16,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert_rounded),
                    onSelected: (v) {
                      if (v == 'edit') onEdit();
                      if (v == 'primary') onSetPrimary();
                      if (v == 'delete') onDelete();
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(value: 'edit', child: Text(s.edit)),
                      if (!contact.isPrimary)
                        PopupMenuItem(
                          value: 'primary',
                          child: Text(s.setMainSos),
                        ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text(s.remove),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onCall,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.call,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.call_rounded, size: 26),
                  label: Text(s.callPerson(contact.name)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.photoPath, required this.initial});

  final String? photoPath;
  final String initial;

  @override
  Widget build(BuildContext context) {
    final fallback = CircleAvatar(
      radius: 30,
      backgroundColor: const Color(0xFFFCEAEA),
      child: Text(
        initial,
        style: const TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w800,
          color: AppColors.call,
        ),
      ),
    );
    if (photoPath == null) return fallback;
    return ClipOval(
      child: Image.file(
        File(photoPath!),
        width: 60,
        height: 60,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => fallback,
      ),
    );
  }
}

class _ContactEditorSheet extends StatefulWidget {
  const _ContactEditorSheet({this.existing});

  final FamilyContact? existing;

  @override
  State<_ContactEditorSheet> createState() => _ContactEditorSheetState();
}

class _ContactEditorSheetState extends State<_ContactEditorSheet> {
  final _repo = sl<ContactRepository>();
  final _picker = ImagePicker();
  late final TextEditingController _name;
  late final TextEditingController _number;
  late final TextEditingController _relation;
  String? _photoPath;
  bool _isPrimary = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _name = TextEditingController(text: e?.name ?? '');
    _number = TextEditingController(text: e?.number ?? '');
    _relation = TextEditingController(text: e?.relation ?? '');
    _photoPath = e?.photoPath;
    _isPrimary = e?.isPrimary ?? _repo.getAll().isEmpty;
  }

  @override
  void dispose() {
    _name.dispose();
    _number.dispose();
    _relation.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 600,
        imageQuality: 80,
      );
      if (file == null) return;
      final dir = await getApplicationDocumentsDirectory();
      final dest = p.join(
        dir.path,
        'contact_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
      await File(file.path).copy(dest);
      if (mounted) setState(() => _photoPath = dest);
    } catch (_) {}
  }

  Future<void> _save() async {
    final s = AppStrings.of(context);
    final name = _name.text.trim();
    final number = _number.text.replaceAll(RegExp(r'[\s\-()]'), '');
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.enterNameErr)),
      );
      return;
    }
    if (number.isEmpty || !RegExp(r'^\+?\d{3,}$').hasMatch(number)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.enterValidPhoneErr)),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final contact = FamilyContact(
        id: widget.existing?.id ?? DateTime.now().millisecondsSinceEpoch % 2000000000,
        name: name,
        number: number,
        relation: _relation.text.trim(),
        photoPath: _photoPath,
        isPrimary: _isPrimary,
      );
      await _repo.upsert(contact);
      if (mounted) Navigator.of(context).pop(true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.existing == null ? s.addContact : s.editContact,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 16),
            Center(
              child: GestureDetector(
                onTap: _pickPhoto,
                child: Column(
                  children: [
                    _Avatar(
                      photoPath: _photoPath,
                      initial: _name.text.trim().isNotEmpty
                          ? _name.text.trim()[0].toUpperCase()
                          : '+',
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _photoPath == null ? s.addPhoto : s.changePhoto,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              onChanged: (_) => setState(() {}),
              style: const TextStyle(fontSize: 19),
              decoration: InputDecoration(
                labelText: s.nameHint,
                prefixIcon: const Icon(Icons.person_outline_rounded),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _number,
              keyboardType: TextInputType.phone,
              style: const TextStyle(fontSize: 19),
              decoration: InputDecoration(
                labelText: s.phoneLabel,
                prefixIcon: const Icon(Icons.phone_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _relation,
              style: const TextStyle(fontSize: 19),
              decoration: InputDecoration(
                labelText: s.roleLabel,
                prefixIcon: const Icon(Icons.badge_outlined),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final r in s.relations)
                  ActionChip(
                    label: Text(r),
                    onPressed: () => setState(() => _relation.text = r),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                s.mainSosContact,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              subtitle: Text(s.mainSosSub),
              value: _isPrimary,
              onChanged: (v) => setState(() => _isPrimary = v),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: const Icon(Icons.check_rounded, size: 26),
                label: Text(s.saveContact),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

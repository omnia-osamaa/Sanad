import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../../../core/injection.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme.dart';
import '../data/audio_service.dart';
import '../domain/medicine.dart';
import 'medicines_cubit.dart';

class AddMedicinePage extends StatefulWidget {
  const AddMedicinePage({super.key, this.existing});

  final Medicine? existing;

  @override
  State<AddMedicinePage> createState() => _AddMedicinePageState();
}

class _AddMedicinePageState extends State<AddMedicinePage> {
  late final TextEditingController _name;
  late final TextEditingController _note;
  late final TextEditingController _pills;
  final _picker = ImagePicker();
  final _recorder = AudioRecorder();
  final _audio = sl<AudioService>();

  late List<MedicineTime> _times;
  String? _photoPath;
  String? _voicePath;
  bool _recording = false;
  bool _saving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _name = TextEditingController(text: e?.name ?? '');
    _note = TextEditingController(text: e?.note ?? '');
    _pills = TextEditingController(
      text: e?.remainingPills != null ? '${e!.remainingPills}' : '',
    );
    _times = e != null
        ? [...e.schedule]
        : [const MedicineTime(hour: 8, minute: 0)];
    _photoPath = e?.photoPath;
    _voicePath = e?.voicePath;
  }

  @override
  void dispose() {
    _name.dispose();
    _note.dispose();
    _pills.dispose();
    _recorder.dispose();
    _audio.stop();
    super.dispose();
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _addTime() async {
    final initial = _times.isNotEmpty
        ? TimeOfDay(hour: (_times.last.hour + 6) % 24, minute: _times.last.minute)
        : const TimeOfDay(hour: 8, minute: 0);
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null) return;
    final next = MedicineTime(hour: picked.hour, minute: picked.minute);
    if (!_times.contains(next)) {
      setState(() {
        _times = [..._times, next]
          ..sort((a, b) => a.minutesOfDay.compareTo(b.minutesOfDay));
      });
    }
  }

  Future<void> _editTime(int index) async {
    final cur = _times[index];
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: cur.hour, minute: cur.minute),
    );
    if (picked == null) return;
    final next = MedicineTime(hour: picked.hour, minute: picked.minute);
    setState(() {
      final copy = [..._times];
      copy[index] = next;
      final unique = copy.toSet().toList()
        ..sort((a, b) => a.minutesOfDay.compareTo(b.minutesOfDay));
      _times = unique;
    });
  }

  void _removeTime(int index) {
    if (_times.length <= 1) return;
    setState(() => _times = [..._times]..removeAt(index));
  }

  Future<void> _takePhoto() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1200,
        imageQuality: 85,
      );
      if (file == null) return;
      final dir = await getApplicationDocumentsDirectory();
      final dest = p.join(
        dir.path,
        'box_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
      await File(file.path).copy(dest);
      if (mounted) setState(() => _photoPath = dest);
    } catch (_) {
      if (mounted) _snack(AppStrings.of(context).couldNotTakePhoto);
    }
  }

  Future<void> _toggleRecording() async {
    try {
      if (_recording) {
        final path = await _recorder.stop();
        if (mounted) {
          setState(() {
            _recording = false;
            if (path != null) _voicePath = path;
          });
        }
        return;
      }
      await _audio.stop();
      if (!await _recorder.hasPermission()) {
        if (mounted) _snack(AppStrings.of(context).micPermissionNeeded);
        return;
      }
      final dir = await getApplicationDocumentsDirectory();
      final path = p.join(
        dir.path,
        'voice_${DateTime.now().millisecondsSinceEpoch}.m4a',
      );
      await _recorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc),
        path: path,
      );
      if (mounted) setState(() => _recording = true);
    } catch (_) {
      if (mounted) {
        setState(() => _recording = false);
        _snack(AppStrings.of(context).couldNotRecord);
      }
    }
  }

  Future<void> _save() async {
    final s = AppStrings.of(context);
    final name = _name.text.trim();
    if (name.isEmpty) {
      _snack(s.enterMedNameErr);
      return;
    }
    if (_recording) await _toggleRecording();
    if (!mounted) return;

    final pillsText = _pills.text.trim();
    int? remainingPills;
    if (pillsText.isNotEmpty) {
      remainingPills = int.tryParse(pillsText);
      if (remainingPills == null || remainingPills < 0) {
        _snack(s.enterValidPillsErr);
        return;
      }
    }

    setState(() => _saving = true);
    final cubit = context.read<MedicinesCubit>();
    try {
      if (_isEditing) {
        final updated = widget.existing!.copyWith(
          name: name,
          note: _note.text.trim(),
          times: _times,
          hour: _times.first.hour,
          minute: _times.first.minute,
          photoPath: _photoPath,
          clearPhoto: _photoPath == null,
          voicePath: _voicePath,
          clearVoice: _voicePath == null,
          remainingPills: remainingPills,
          clearPills: remainingPills == null,
        );
        await cubit.update(updated);
      } else {
        await cubit.add(
          name: name,
          note: _note.text.trim(),
          times: _times,
          photoPath: _photoPath,
          voicePath: _voicePath,
          remainingPills: remainingPills,
        );
      }
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) _snack(s.couldNotSaveMed);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _section({required String title, required List<Widget> children}) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 14),
            ...children,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? s.editMedicine : s.addMedicine)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            _section(
              title: s.medicineDetails,
              children: [
                TextField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  style: const TextStyle(fontSize: 20),
                  decoration: InputDecoration(
                    labelText: s.medicineName,
                    prefixIcon: const Icon(Icons.medication_outlined),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _note,
                  style: const TextStyle(fontSize: 20),
                  decoration: InputDecoration(
                    labelText: s.noteHint,
                    prefixIcon: const Icon(Icons.notes_rounded),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _pills,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(fontSize: 20),
                  decoration: InputDecoration(
                    labelText: s.pillsRemainingOpt,
                    hintText: s.pillsHint,
                    prefixIcon: const Icon(Icons.inventory_2_outlined),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _section(
              title: s.dailyTimes(_times.length),
              children: [
                for (var i = 0; i < _times.length; i++) ...[
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _editTime(i),
                          icon: const Icon(Icons.access_time_rounded, size: 24),
                          label: Text(_times[i].formatLabel(isArabic: s.isAr)),
                        ),
                      ),
                      if (_times.length > 1) ...[
                        const SizedBox(width: 8),
                        IconButton.filledTonal(
                          tooltip: s.remove,
                          onPressed: () => _removeTime(i),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
                SizedBox(
                  width: double.infinity,
                  child: TextButton.icon(
                    onPressed: _addTime,
                    icon: const Icon(Icons.add_alarm_rounded, size: 24),
                    label: Text(
                      s.addAnotherTime,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _section(
              title: s.photoOfBox,
              children: [
                if (_photoPath != null) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Image.file(
                      File(_photoPath!),
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _takePhoto,
                    icon: const Icon(Icons.photo_camera_rounded, size: 26),
                    label: Text(
                      _photoPath == null ? s.takePhotoBox : s.retakePhoto,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _section(
              title: s.voiceFromFamily,
              children: [
                Text(
                  s.voiceHint,
                  style: TextStyle(
                    fontSize: 16,
                    height: 1.45,
                    color: cs.onSurfaceVariant,
                  ),
                ),
                if (_recording) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFCEAEA),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.fiber_manual_record_rounded,
                          size: 16,
                          color: AppColors.call,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          s.recording,
                          style: const TextStyle(
                            color: AppColors.call,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _toggleRecording,
                    style: FilledButton.styleFrom(
                      backgroundColor: _recording ? AppColors.call : cs.primary,
                    ),
                    icon: Icon(
                      _recording ? Icons.stop_rounded : Icons.mic_rounded,
                      size: 26,
                    ),
                    label: Text(
                      _recording
                          ? s.stopRecording
                          : (_voicePath == null
                              ? s.recordMessage
                              : s.recordAgain),
                    ),
                  ),
                ),
                if (_voicePath != null && !_recording) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final ok = await _audio.play(_voicePath!);
                        if (!ok && mounted) _snack(s.couldNotPlayMsg);
                      },
                      icon: const Icon(Icons.play_arrow_rounded, size: 28),
                      label: Text(s.playMessage),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _saving ? null : _save,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.medicines,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.check_rounded, size: 28),
                label: Text(_isEditing ? s.saveChanges : s.saveMedicine),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

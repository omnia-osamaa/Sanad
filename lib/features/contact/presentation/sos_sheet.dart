import 'package:flutter/material.dart';

import '../../../core/injection.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme.dart';
import '../data/contact_repository.dart';
import '../data/sos_service.dart';
import '../presentation/contact_page.dart';

Future<void> showSosSheet(BuildContext context) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => const _SosSheetContent(),
  );
}

class _SosSheetContent extends StatefulWidget {
  const _SosSheetContent();

  @override
  State<_SosSheetContent> createState() => _SosSheetContentState();
}

class _SosSheetContentState extends State<_SosSheetContent> {
  final _sos = SosService();
  final _contacts = sl<ContactRepository>();
  bool _locating = false;
  String? _status;

  Future<void> _sendVia({required bool whatsapp}) async {
    final s = AppStrings.of(context);
    final primary = _contacts.primary;
    if (primary == null) {
      Navigator.of(context).pop();
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const ContactPage()),
      );
      return;
    }

    setState(() {
      _locating = true;
      _status = s.gettingLocation;
    });

    final result = await _sos.buildSosMessage(
      personName: primary.name,
      isArabic: s.isAr,
    );
    if (!mounted) return;

    final ok = whatsapp
        ? await _sos.sendWhatsApp(primary.number, result.message)
        : await _sos.sendSms(primary.number, result.message);

    if (!mounted) return;
    setState(() {
      _locating = false;
      _status = ok
          ? (result.mapsUrl != null ? s.locationReady : s.locationUnavailable)
          : s.couldNotOpenApp(whatsapp);
    });
  }

  Future<void> _callNow() async {
    final s = AppStrings.of(context);
    final primary = _contacts.primary;
    if (primary == null) {
      Navigator.of(context).pop();
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const ContactPage()),
      );
      return;
    }
    final ok = await _sos.call(primary.number);
    if (!ok && mounted) {
      setState(() => _status = s.couldNotOpenPhone);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final primary = _contacts.primary;
    final cs = Theme.of(context).colorScheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: cs.outline,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 18),
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: Color(0xFFFCEAEA),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.emergency_rounded,
                color: AppColors.call,
                size: 40,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              s.emergencySos,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 6),
            Text(
              primary == null
                  ? s.sosNoContact
                  : s.sosSubtitle(primary.name, primary.number),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                height: 1.4,
                color: cs.onSurfaceVariant,
              ),
            ),
            if (_status != null) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: cs.primaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (_locating) ...[
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Flexible(
                      child: Text(
                        _status!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: cs.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _locating ? null : _callNow,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.call,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.call_rounded, size: 26),
                label: Text(
                  primary == null ? s.addFirstContact : s.callNow(primary.name),
                ),
              ),
            ),
            if (primary != null) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _locating ? null : () => _sendVia(whatsapp: false),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.magnifier,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.sms_rounded, size: 26),
                  label: Text(s.sendSmsLocation),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _locating ? null : () => _sendVia(whatsapp: true),
                  icon: const Icon(Icons.share_location_rounded, size: 26),
                  label: Text(s.sendWhatsAppLocation),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

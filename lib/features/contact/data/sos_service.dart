import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

class SosLocationResult {
  const SosLocationResult({required this.message, this.mapsUrl});

  final String message;
  final String? mapsUrl;
}

class SosService {
  /// Tries to get the current GPS location and compose an SOS message.
  /// Always falls back gracefully to a message without coordinates if GPS is off.
  Future<SosLocationResult> buildSosMessage({
    String? personName,
    bool isArabic = false,
  }) async {
    final target = personName != null && personName.isNotEmpty ? ' $personName' : '';
    final fallbackMsg = isArabic
        ? 'طوارئ!$target أنا محتاج مساعدة دلوقتي. من فضلك اتصل بي فورًا.'
        : 'EMERGENCY!$target I need help right now. Please call me immediately.';
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return SosLocationResult(message: fallbackMsg);
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return SosLocationResult(message: fallbackMsg);
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 8),
        ),
      );
      final mapsUrl =
          'https://maps.google.com/?q=${pos.latitude.toStringAsFixed(6)},${pos.longitude.toStringAsFixed(6)}';
      return SosLocationResult(
        mapsUrl: mapsUrl,
        message: isArabic
            ? 'طوارئ!$target أنا محتاج مساعدة دلوقتي. موقعي الحالي: $mapsUrl'
            : 'EMERGENCY!$target I need help right now. '
                'My current location: $mapsUrl',
      );
    } catch (_) {
      return SosLocationResult(message: fallbackMsg);
    }
  }

  Future<bool> call(String number) async {
    try {
      return await launchUrl(
        Uri(scheme: 'tel', path: number),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      return false;
    }
  }

  Future<bool> sendSms(String number, String message) async {
    try {
      final uri = Uri(
        scheme: 'sms',
        path: number,
        queryParameters: {'body': message},
      );
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  Future<bool> sendWhatsApp(String number, String message) async {
    try {
      final digits = number.replaceAll(RegExp(r'[^\d]'), '');
      final uri = Uri.parse(
        'https://wa.me/$digits?text=${Uri.encodeComponent(message)}',
      );
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}

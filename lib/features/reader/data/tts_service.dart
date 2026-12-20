import 'package:flutter_tts/flutter_tts.dart';

/// Text-to-speech wrapper supporting English and Arabic with automatic
/// chunking for long strings.
class TtsService {
  final FlutterTts _tts = FlutterTts();
  static const int _maxChunk = 3000;
  int _run = 0;
  String _currentLang = 'en';

  /// Called when a full text has been spoken to the end.
  void Function()? onFinished;

  Future<void> init({String languageCode = 'en'}) async {
    try {
      await _tts.setSpeechRate(0.35);
      await _tts.setVolume(1.0);
      await _tts.awaitSpeakCompletion(true);
      await setLanguage(languageCode);
    } catch (_) {
      // Some emulators have no TTS engine; the app still works without voice.
    }
  }

  Future<void> setLanguage(String languageCode) async {
    _currentLang = languageCode == 'ar' ? 'ar' : 'en';
    try {
      if (_currentLang == 'ar') {
        final candidates = ['ar-EG', 'ar-SA', 'ar'];
        var set = false;
        for (final loc in candidates) {
          final available = await _tts.isLanguageAvailable(loc);
          if (available == true || available == 1) {
            await _tts.setLanguage(loc);
            set = true;
            break;
          }
        }
        if (!set) await _tts.setLanguage('ar');
      } else {
        await _tts.setLanguage('en-US');
      }
    } catch (_) {}
  }

  Future<void> setSlow(bool slow) async {
    try {
      await _tts.setSpeechRate(slow ? 0.35 : 0.5);
    } catch (_) {}
  }

  Future<void> speak(String text) async {
    final id = ++_run;
    try {
      await _tts.stop();
      for (final chunk in _chunks(text.replaceAll(RegExp(r'\s*\n\s*'), ' '))) {
        if (id != _run) return;
        await _tts.speak(chunk);
      }
      if (id == _run) onFinished?.call();
    } catch (_) {
      if (id == _run) onFinished?.call();
    }
  }

  Future<void> stop() async {
    _run++;
    try {
      await _tts.stop();
    } catch (_) {}
  }

  Iterable<String> _chunks(String text) sync* {
    final parts = text.split(RegExp(r'(?<=[.!?؟])\s+'));
    var buffer = '';
    for (var part in parts) {
      while (part.length > _maxChunk) {
        if (buffer.isNotEmpty) {
          yield buffer;
          buffer = '';
        }
        yield part.substring(0, _maxChunk);
        part = part.substring(_maxChunk);
      }
      if (buffer.isNotEmpty && buffer.length + part.length + 1 > _maxChunk) {
        yield buffer;
        buffer = part;
      } else {
        buffer = buffer.isEmpty ? part : '$buffer $part';
      }
    }
    if (buffer.trim().isNotEmpty) yield buffer;
  }
}

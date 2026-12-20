import 'dart:io';

import 'package:audioplayers/audioplayers.dart';

/// Plays the voice messages recorded by family members.
class AudioService {
  final AudioPlayer _player = AudioPlayer();

  Future<bool> play(String path) async {
    try {
      if (!await File(path).exists()) return false;
      await _player.stop();
      await _player.play(DeviceFileSource(path));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> stop() async {
    try {
      await _player.stop();
    } catch (_) {}
  }
}

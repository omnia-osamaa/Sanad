import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/reader/data/tts_service.dart';
import '../injection.dart';
import '../settings/settings_cubit.dart';

/// Wraps any button/widget so a long press announces its label aloud
/// when the "Speak button names" accessibility setting is enabled.
class Speakable extends StatelessWidget {
  const Speakable({
    super.key,
    required this.label,
    required this.child,
  });

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onLongPress: () {
        final enabled = context.read<SettingsCubit>().state.speakOnLongPress;
        if (enabled && sl.isRegistered<TtsService>()) {
          sl<TtsService>().speak(label);
        }
      },
      child: child,
    );
  }
}

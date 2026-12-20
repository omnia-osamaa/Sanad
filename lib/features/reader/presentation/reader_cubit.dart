import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/injection.dart';
import '../../../core/settings/settings_cubit.dart';
import '../data/ocr_service.dart';
import '../data/tts_service.dart';

enum ReaderStatus { idle, scanning, done, empty, error }

class ReaderState extends Equatable {
  const ReaderState({
    this.status = ReaderStatus.idle,
    this.text = '',
    this.speaking = false,
    this.slow = true,
  });

  final ReaderStatus status;
  final String text;
  final bool speaking;
  final bool slow;

  ReaderState copyWith({
    ReaderStatus? status,
    String? text,
    bool? speaking,
    bool? slow,
  }) {
    return ReaderState(
      status: status ?? this.status,
      text: text ?? this.text,
      speaking: speaking ?? this.speaking,
      slow: slow ?? this.slow,
    );
  }

  @override
  List<Object?> get props => [status, text, speaking, slow];
}

class ReaderCubit extends Cubit<ReaderState> {
  ReaderCubit(this._ocr, this._tts) : super(const ReaderState()) {
    _tts.onFinished = () {
      if (!isClosed) emit(state.copyWith(speaking: false));
    };
  }

  final OcrService _ocr;
  final TtsService _tts;
  final ImagePicker _picker = ImagePicker();

  static const String noTextMessage =
      'I could not find any text. Please try again with more light '
      'and hold the phone steady.';

  static const String noTextMessageAr =
      'لم أجد أي نص. حاول مرة أخرى بإضاءة أوضح مع تثبيت الهاتف.';

  Future<void> scan(ImageSource source) async {
    try {
      final file = await _picker.pickImage(source: source, imageQuality: 90);
      if (file == null) return;
      await scanPath(file.path);
    } catch (_) {
      if (!isClosed) {
        emit(state.copyWith(status: ReaderStatus.error, speaking: false));
      }
    }
  }

  Future<void> scanPath(String imagePath) async {
    try {
      await _tts.stop();
      emit(state.copyWith(status: ReaderStatus.scanning, speaking: false));

      final text = await _ocr.read(imagePath);
      if (isClosed) return;

      if (text.isEmpty) {
        final isAr = sl.isRegistered<SettingsCubit>() &&
            sl<SettingsCubit>().state.isArabic;
        emit(state.copyWith(status: ReaderStatus.empty, text: '', speaking: true));
        await _tts.speak(isAr ? noTextMessageAr : noTextMessage);
        return;
      }

      emit(state.copyWith(status: ReaderStatus.done, text: text, speaking: true));
      await _tts.speak(text);
    } catch (_) {
      if (!isClosed) {
        emit(state.copyWith(status: ReaderStatus.error, speaking: false));
      }
    }
  }

  Future<void> replay() async {
    if (state.text.isEmpty) return;
    emit(state.copyWith(speaking: true));
    await _tts.speak(state.text);
  }

  Future<void> stop() async {
    await _tts.stop();
    if (!isClosed) emit(state.copyWith(speaking: false));
  }

  Future<void> toggleSpeed() async {
    final slow = !state.slow;
    await _tts.setSlow(slow);
    if (isClosed) return;
    emit(state.copyWith(slow: slow));
    if (state.speaking) await replay();
  }

  @override
  Future<void> close() {
    _tts.onFinished = null;
    _tts.stop();
    return super.close();
  }
}

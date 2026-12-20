import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/injection.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme.dart';
import 'reader_cubit.dart';

class ReaderPage extends StatelessWidget {
  const ReaderPage({super.key, this.initialImagePath});

  final String? initialImagePath;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = sl<ReaderCubit>();
        if (initialImagePath != null) cubit.scanPath(initialImagePath!);
        return cubit;
      },
      child: const _ReaderView(),
    );
  }
}

class _ReaderView extends StatelessWidget {
  const _ReaderView();

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(s.readToMe)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: BlocBuilder<ReaderCubit, ReaderState>(
            builder: (context, state) {
              final cubit = context.read<ReaderCubit>();
              final busy = state.status == ReaderStatus.scanning;
              return Column(
                children: [
                  Expanded(child: _Body(state: state)),
                  const SizedBox(height: 16),
                  if (state.status == ReaderStatus.empty && state.speaking) ...[
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: cubit.stop,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.call,
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.stop_rounded, size: 28),
                        label: Text(s.stopSpeaking),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (state.status == ReaderStatus.done) ...[
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Row(
                          children: [
                            Expanded(
                              child: FilledButton.icon(
                                onPressed:
                                    state.speaking ? cubit.stop : cubit.replay,
                                style: FilledButton.styleFrom(
                                  backgroundColor: state.speaking
                                      ? AppColors.call
                                      : AppColors.primary,
                                  foregroundColor: Colors.white,
                                ),
                                icon: Icon(
                                  state.speaking
                                      ? Icons.stop_rounded
                                      : Icons.replay_rounded,
                                  size: 26,
                                ),
                                label: Text(state.speaking ? s.stop : s.replay),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: cubit.toggleSpeed,
                                icon: const Icon(Icons.speed_rounded, size: 26),
                                label: Text(state.slow ? s.slow : s.normal),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed:
                          busy ? null : () => cubit.scan(ImageSource.camera),
                      icon: const Icon(Icons.photo_camera_rounded, size: 28),
                      label: Text(s.takePhoto),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed:
                          busy ? null : () => cubit.scan(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_rounded, size: 28),
                      label: Text(s.choosePhoto),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.state});

  final ReaderState state;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final cs = Theme.of(context).colorScheme;

    switch (state.status) {
      case ReaderStatus.idle:
        return _HeroCard(
          icon: Icons.menu_book_rounded,
          iconBg: cs.primaryContainer,
          iconColor: cs.onPrimaryContainer,
          title: s.pointAndListen,
          text: s.readerIdleText,
          tip: s.readerTip,
        );
      case ReaderStatus.scanning:
        return Card(
          child: SizedBox(
            width: double.infinity,
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(strokeWidth: 5),
                  const SizedBox(height: 22),
                  Text(
                    s.readingPhoto,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    s.holdOn,
                    style: TextStyle(fontSize: 16, color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
        );
      case ReaderStatus.empty:
        return _HeroCard(
          icon: Icons.search_off_rounded,
          iconBg: AppColors.amberSoft,
          iconColor: AppColors.amber,
          title: s.noTextFoundTitle,
          text: s.noTextFoundMsg,
        );
      case ReaderStatus.error:
        return _HeroCard(
          icon: Icons.error_outline_rounded,
          iconBg: const Color(0xFFFCEAEA),
          iconColor: AppColors.call,
          title: s.couldNotReadTitle,
          text: s.couldNotReadMsg,
        );
      case ReaderStatus.done:
        return Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: state.speaking
                        ? cs.primaryContainer
                        : cs.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        state.speaking
                            ? Icons.volume_up_rounded
                            : Icons.article_rounded,
                        size: 18,
                        color: state.speaking
                            ? cs.onPrimaryContainer
                            : cs.onSurfaceVariant,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        state.speaking ? s.readingAloud : s.scannedText,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: state.speaking
                              ? cs.onPrimaryContainer
                              : cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: Scrollbar(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: SelectableText(
                      state.text,
                      style: const TextStyle(fontSize: 24, height: 1.5),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
    }
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.text,
    this.tip,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String text;
  final String? tip;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      child: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      color: iconBg,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, size: 48, color: iconColor),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    text,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 19,
                      height: 1.45,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                  if (tip != null) ...[
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.lightbulb_outline_rounded,
                            size: 18,
                            color: AppColors.amber,
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              tip!,
                              style: TextStyle(
                                fontSize: 14,
                                color: cs.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/reader/data/tts_service.dart';
import '../injection.dart';
import '../l10n/app_strings.dart';
import '../settings/settings_cubit.dart';
import '../theme.dart';

/// Sleek, high-contrast feature tile used on the home screen.
class BigButton extends StatelessWidget {
  const BigButton({
    super.key,
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.darkColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final Color darkColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hc = context.select<SettingsCubit, bool>((c) => c.state.highContrast);
    final isAr = AppStrings.of(context).isAr;

    return Semantics(
      button: true,
      label: '$label. $subtitle',
      hint: isAr
          ? 'اضغط مرتين للفتح. اضغط مطوّلًا لسماع الاسم.'
          : 'Double tap to open. Long press to hear the name.',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          color: hc ? AppColors.hcSurface : null,
          border: hc ? Border.all(color: AppColors.hcYellow, width: 2.5) : null,
          gradient: hc
              ? null
              : LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [color, darkColor],
                ),
          boxShadow: hc
              ? null
              : [
                  BoxShadow(
                    color: darkColor.withValues(alpha: 0.24),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(26),
          child: InkWell(
            borderRadius: BorderRadius.circular(26),
            splashColor: hc ? AppColors.hcYellow.withValues(alpha: 0.25) : Colors.white24,
            highlightColor: Colors.white12,
            onTap: onTap,
            onLongPress: () {
              final speak = context.read<SettingsCubit>().state.speakOnLongPress;
              if (speak && sl.isRegistered<TtsService>()) {
                sl<TtsService>().speak('$label. $subtitle');
              }
            },
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: hc
                              ? AppColors.hcYellow
                              : Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Icon(
                          icon,
                          size: 32,
                          color: hc ? Colors.black : Colors.white,
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_rounded,
                        color: hc
                            ? AppColors.hcYellow
                            : Colors.white.withValues(alpha: 0.72),
                        size: 24,
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: hc ? AppColors.hcYellow : Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: hc
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.88),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

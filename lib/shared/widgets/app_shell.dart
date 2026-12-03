import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';
import '../../core/theme/app_colors.dart';
import '../../core/cdn/cdn_resolver.dart';
import '../../features/auth/auth_notifier.dart';
import '../../features/timer/timer_notifier.dart';
import 'studicon_avatar.dart';
import '../../core/theme/theme_palette.dart';
import '../../core/localization/app_translation.dart';
import '../../features/timer/focus_mode_notifier.dart';
import '../../features/settings/settings_notifier.dart';
import 'classic_top_tabs.dart';
import 'classic_zoom.dart';
import 'sidebar_nav.dart';

class AppShell extends ConsumerWidget {
  final Widget child;
  final String currentRoute;

  const AppShell({
    super.key,
    required this.child,
    required this.currentRoute,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final focusState = ref.watch(focusModeProvider);
    final isFocusActive = focusState.isStrictFocus || focusState.isMiniPlayer;
    final classicZoom = ref.watch(settingsNotifierProvider.select((s) => s.classicYptLook));
    final topTabs = ref.watch(settingsNotifierProvider.select((s) => s.classicTopTabs));
    final t = ref.watch(appTranslationProvider);
    final palette = context.palette;
    if (focusState.isStudiconPopup) {
      final user = ref.watch(authStateProvider).user;
      final timerState = ref.watch(timerNotifierProvider);
      final isStudying = timerState.isRunning && !timerState.isPaused;
      final scale = focusState.studiconScale;
      final totalSeconds = timerState.todayTotalMs ~/ 1000;
      final h = (totalSeconds ~/ 3600).toString().padLeft(2, '0');
      final m = ((totalSeconds % 3600) ~/ 60).toString().padLeft(2, '0');
      final s = (totalSeconds % 60).toString().padLeft(2, '0');
      final pose = CdnResolver.resolvePose(
        isStudying: isStudying,
        isPaused: timerState.isPaused,
        studyMs: timerState.todayTotalMs,
        dailyGoalMs: timerState.dailyGoalMinutes * 60 * 1000,
      );

      return Scaffold(
        backgroundColor: palette.surface,
        body: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onPanStart: (_) {
            try {
              windowManager.startDragging();
            } catch (_) {}
          },
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: isStudying
                    ? AppColors.success.withValues(alpha: 0.6)
                    : palette.border,
                width: 1.5,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            icon: Icon(Icons.remove_rounded,
                                size: 16, color: palette.textSecondary),
                            onPressed: () => ref
                                .read(focusModeProvider.notifier)
                                .setStudiconScale(scale - 0.15),
                          ),
                          IconButton(
                            icon: Icon(Icons.add_rounded,
                                size: 16, color: palette.textSecondary),
                            onPressed: () => ref
                                .read(focusModeProvider.notifier)
                                .setStudiconScale(scale + 0.15),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: Icon(Icons.open_in_full_rounded,
                            size: 16, color: palette.textSecondary),
                        onPressed: () => ref
                            .read(focusModeProvider.notifier)
                            .toggleStudiconPopup(),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Center(
                    child: StudiconAvatar(
                      studiconId: isStudying ? (user?.studiconId ?? -1) : -1,
                      isStudying: isStudying,
                      pose: pose,
                      size: 110 * scale,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    '$h:$m:$s',
                    style: TextStyle(
                      color: palette.textPrimary,
                      fontWeight: FontWeight.w800,
                      fontSize: 16 * scale,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: palette.background,
      body: Stack(
        children: [
          if (topTabs)
            Column(
              children: [
                if (!isFocusActive) ClassicTopTabs(currentRoute: currentRoute),
                Expanded(
                  child: classicZoom ? ClassicZoom(child: child) : child,
                ),
              ],
            )
          else
            Row(
              children: [
                if (!isFocusActive) ...[
                  SidebarNav(currentRoute: currentRoute),
                  Container(
                    width: 1,
                    color: palette.border,
                  ),
                ],
                Expanded(
                  child: classicZoom ? ClassicZoom(child: child) : child,
                ),
              ],
            ),

          // Floating Exit Focus Button when in Focus Mode
          if (isFocusActive)
            Positioned(
              top: 16,
              left: 16,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => ref.read(focusModeProvider.notifier).exitFocusModes(),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: palette.surface.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: palette.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.close_fullscreen_rounded, size: 16, color: palette.textSecondary),
                        const SizedBox(width: 8),
                        Text(
                          t.tr('exit_focus', fallback: 'Sair do Foco'),
                          style: TextStyle(color: palette.textPrimary, fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';

class FocusModeState {
  final bool isStrictFocus;
  final bool isMiniPlayer;
  final bool isFullscreen;
  final bool isStudiconPopup;
  final double studiconScale;

  const FocusModeState({
    this.isStrictFocus = false,
    this.isMiniPlayer = false,
    this.isFullscreen = false,
    this.isStudiconPopup = false,
    this.studiconScale = 1.0,
  });

  FocusModeState copyWith({
    bool? isStrictFocus,
    bool? isMiniPlayer,
    bool? isFullscreen,
    bool? isStudiconPopup,
    double? studiconScale,
  }) {
    return FocusModeState(
      isStrictFocus: isStrictFocus ?? this.isStrictFocus,
      isMiniPlayer: isMiniPlayer ?? this.isMiniPlayer,
      isFullscreen: isFullscreen ?? this.isFullscreen,
      isStudiconPopup: isStudiconPopup ?? this.isStudiconPopup,
      studiconScale: studiconScale ?? this.studiconScale,
    );
  }
}

class FocusModeNotifier extends StateNotifier<FocusModeState> {
  FocusModeNotifier() : super(const FocusModeState());

  Future<void> toggleStrictFocus() async {
    final next = !state.isStrictFocus;
    state = state.copyWith(isStrictFocus: next);
  }

  Future<void> toggleFullscreen() async {
    final next = !state.isFullscreen;
    state = state.copyWith(isFullscreen: next);
    try {
      await windowManager.setFullScreen(next);
    } catch (_) {}
  }

  Future<void> toggleMiniPlayer() async {
    final next = !state.isMiniPlayer;
    state = state.copyWith(
      isMiniPlayer: next,
      isStudiconPopup: false,
      isStrictFocus: next ? true : state.isStrictFocus,
    );

    try {
      if (next) {
        await windowManager.setMinimumSize(const Size(360, 240));
        await windowManager.setSize(const Size(360, 240));
        await windowManager.setAlwaysOnTop(true);
        await windowManager.setResizable(false);
      } else {
        await windowManager.setMinimumSize(const Size(800, 600));
        await windowManager.setSize(const Size(1280, 800));
        await windowManager.setAlwaysOnTop(false);
        await windowManager.setResizable(true);
        await windowManager.center();
      }
    } catch (_) {}
  }

  Future<void> toggleStudiconPopup() async {
    final next = !state.isStudiconPopup;
    state = state.copyWith(
      isStudiconPopup: next,
      isMiniPlayer: false,
    );

    try {
      if (next) {
        if (await windowManager.isMaximized()) {
          await windowManager.unmaximize();
        }
        await windowManager.setMinimumSize(const Size(110, 130));
        final w = (160 * state.studiconScale).clamp(120.0, 380.0);
        final h = (185 * state.studiconScale).clamp(140.0, 420.0);
        await windowManager.setResizable(true);
        await windowManager.setSize(Size(w, h));
        await windowManager.setAlwaysOnTop(true);
      } else {
        await windowManager.setAlwaysOnTop(false);
        await windowManager.setMinimumSize(const Size(800, 600));
        await windowManager.setResizable(true);
        await windowManager.setSize(const Size(1280, 800));
        await windowManager.center();
      }
    } catch (_) {}
  }

  Future<void> setStudiconScale(double newScale) async {
    final clamped = newScale.clamp(0.75, 2.2);
    state = state.copyWith(studiconScale: clamped);
    if (state.isStudiconPopup) {
      try {
        await windowManager.setMinimumSize(const Size(110, 130));
        await windowManager.setSize(Size(160 * clamped, 185 * clamped));
      } catch (_) {}
    }
  }

  Future<void> exitFocusModes() async {
    state = state.copyWith(
      isStrictFocus: false,
      isMiniPlayer: false,
      isFullscreen: false,
      isStudiconPopup: false,
    );
    try {
      await windowManager.setFullScreen(false);
      await windowManager.setMinimumSize(const Size(800, 600));
      await windowManager.setSize(const Size(1280, 800));
      await windowManager.setAlwaysOnTop(false);
      await windowManager.setResizable(true);
    } catch (_) {}
  }
}

final focusModeProvider =
    StateNotifierProvider<FocusModeNotifier, FocusModeState>((ref) {
  return FocusModeNotifier();
});

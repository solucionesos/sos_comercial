import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ThemeState {
  final ThemeMode themeMode;
  final double textScaleFactor;

  const ThemeState({
    required this.themeMode,
    required this.textScaleFactor,
  });

  factory ThemeState.initial() {
    return const ThemeState(
      themeMode: ThemeMode.system,
      textScaleFactor: 1.0,
    );
  }

  ThemeState copyWith({
    ThemeMode? themeMode,
    double? textScaleFactor,
  }) {
    return ThemeState(
      themeMode: themeMode ?? this.themeMode,
      textScaleFactor: textScaleFactor ?? this.textScaleFactor,
    );
  }
}

class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit() : super(ThemeState.initial());

  void updateThemeMode(ThemeMode mode) {
    emit(state.copyWith(themeMode: mode));
  }

  void updateTextScaleFactor(double scale) {
    emit(state.copyWith(textScaleFactor: scale));
  }
}

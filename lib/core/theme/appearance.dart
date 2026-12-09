import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../shared/providers/firebase_providers.dart';
import '../storage/prefs_service.dart';

/// App-wide colour theme. Sepia is a warm paper look for long reading.
enum AppearanceTheme {
  system,
  light,
  sepia,
  dark;

  static AppearanceTheme fromWire(String? wire) =>
      values.where((t) => t.name == wire).firstOrNull ?? system;

  ThemeMode get mode => switch (this) {
    system => ThemeMode.system,
    light || sepia => ThemeMode.light,
    dark => ThemeMode.dark,
  };
}

/// How articles look on this device (Reading appearance sheet).
@immutable
class Appearance {
  const Appearance({
    this.theme = AppearanceTheme.system,
    this.textSize = defaultTextSize,
    this.dimImages = true,
  });

  final AppearanceTheme theme;

  /// Step into [textScales]; 1 is the default size.
  final int textSize;
  final bool dimImages;

  static const textScales = [0.9, 1.0, 1.15, 1.3, 1.5];
  static const defaultTextSize = 1;

  /// Multiplier on top of the phone's own text size, for article text.
  double get textScale => textScales[textSize.clamp(0, textScales.length - 1)];

  Appearance copyWith({
    AppearanceTheme? theme,
    int? textSize,
    bool? dimImages,
  }) => Appearance(
    theme: theme ?? this.theme,
    textSize: textSize ?? this.textSize,
    dimImages: dimImages ?? this.dimImages,
  );

  @override
  bool operator ==(Object other) =>
      other is Appearance &&
      other.theme == theme &&
      other.textSize == textSize &&
      other.dimImages == dimImages;

  @override
  int get hashCode => Object.hash(theme, textSize, dimImages);
}

class AppearanceNotifier extends Notifier<Appearance> {
  PrefsService get _prefs => ref.read(prefsProvider);

  @override
  Appearance build() {
    final prefs = ref.watch(prefsProvider);
    return Appearance(
      theme: AppearanceTheme.fromWire(prefs.theme),
      textSize: (prefs.textSize ?? Appearance.defaultTextSize).clamp(
        0,
        Appearance.textScales.length - 1,
      ),
      dimImages: prefs.dimImages ?? true,
    );
  }

  Future<void> setTheme(AppearanceTheme theme) async {
    state = state.copyWith(theme: theme);
    await _prefs.setTheme(theme.name);
  }

  Future<void> setTextSize(int step) async {
    state = state.copyWith(
      textSize: step.clamp(0, Appearance.textScales.length - 1),
    );
    await _prefs.setTextSize(state.textSize);
  }

  Future<void> setDimImages(bool value) async {
    state = state.copyWith(dimImages: value);
    await _prefs.setDimImages(value);
  }
}

/// Device-wide; survives sign-out like the reading level.
final appearanceProvider = NotifierProvider<AppearanceNotifier, Appearance>(
  AppearanceNotifier.new,
);

/// Multiplies the phone's own text scaling, so accessibility sizes still
/// apply on top of the reader's chosen article size.
class MultipliedTextScaler extends TextScaler {
  const MultipliedTextScaler(this.base, this.factor);

  final TextScaler base;
  final double factor;

  @override
  double scale(double fontSize) => base.scale(fontSize) * factor;

  @override
  // ignore: deprecated_member_use
  double get textScaleFactor => base.textScaleFactor * factor;

  @override
  bool operator ==(Object other) =>
      other is MultipliedTextScaler &&
      other.base == base &&
      other.factor == factor;

  @override
  int get hashCode => Object.hash(base, factor);
}

/// Applies the reader's article text size below this point.
class ArticleTextScale extends ConsumerWidget {
  const ArticleTextScale({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final factor = ref.watch(appearanceProvider.select((a) => a.textScale));
    final mq = MediaQuery.of(context);
    if (factor == 1.0) return child;
    return MediaQuery(
      data: mq.copyWith(
        textScaler: MultipliedTextScaler(mq.textScaler, factor),
      ),
      child: child,
    );
  }
}

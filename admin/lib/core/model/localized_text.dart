import 'package:freezed_annotation/freezed_annotation.dart';

part 'localized_text.freezed.dart';

/// One piece of reader-facing text in every content language. English is
/// required; Vietnamese is optional and falls back to English in the app.
@freezed
abstract class LocalizedText with _$LocalizedText {
  const LocalizedText._();

  const factory LocalizedText({@Default('') String en, @Default('') String vi}) =
      _LocalizedText;

  static const empty = LocalizedText();

  bool get isEmpty => en.trim().isEmpty && vi.trim().isEmpty;
  bool get missingVi => en.trim().isNotEmpty && vi.trim().isEmpty;

  String of(String lang) => lang == 'vi' ? vi : en;

  /// English with whitespace trimmed; what is stored in the top-level field.
  String get enValue => en.trim();
  String get viValue => vi.trim();
}

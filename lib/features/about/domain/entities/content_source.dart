import 'package:freezed_annotation/freezed_annotation.dart';

part 'content_source.freezed.dart';

/// Who supplied a set of articles and how they must be credited.
@freezed
abstract class ContentSource with _$ContentSource {
  const factory ContentSource({
    required String id,
    required String name,
    required String creditLine,
    String? url,
  }) = _ContentSource;
}

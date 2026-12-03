/// Which version of an article's text to show.
enum ReadingLevel {
  /// Shorter sentences and simpler words, for roughly ages 6–9.
  junior('junior'),

  /// The standard text, for roughly ages 9 and up.
  standard('standard');

  const ReadingLevel(this.wire);
  final String wire;

  static ReadingLevel fromWire(String? value) => ReadingLevel.values
      .firstWhere((e) => e.wire == value, orElse: () => ReadingLevel.standard);
}

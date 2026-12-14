/// Workflow states shared by articles and quizzes. Readers only ever see
/// `published`. Editors move items between draft and review; admins publish
/// and archive (enforced by firebase/firestore.rules).
enum ContentStatus {
  draft('Draft'),
  review('In review'),
  /// Articles only: publishes itself at `scheduledAt` (publishScheduled
  /// Cloud Function). Readers don't see it until then.
  scheduled('Scheduled'),
  published('Published'),
  archived('Archived');

  const ContentStatus(this.label);
  final String label;

  static ContentStatus parse(Object? v) =>
      ContentStatus.values.where((s) => s.name == v).firstOrNull ?? ContentStatus.draft;

  bool get editorCanSet => this == draft || this == review;
}

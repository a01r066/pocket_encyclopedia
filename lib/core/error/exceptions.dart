/// Thrown by datasources when a document the caller asked for by id is absent.
class NotFoundException implements Exception {
  const NotFoundException(this.what);
  final String what;

  @override
  String toString() => 'NotFoundException($what)';
}

/// Thrown by datasources when a document exists but can't be parsed.
class MalformedDataException implements Exception {
  const MalformedDataException(this.what, [this.cause]);
  final String what;
  final Object? cause;

  @override
  String toString() => 'MalformedDataException($what, $cause)';
}

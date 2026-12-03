import 'package:dartz/dartz.dart';

import '../error/failure.dart';

typedef ResultFuture<T> = Future<Either<Failure, T>>;
typedef ResultVoid = ResultFuture<Unit>;
typedef DataMap = Map<String, dynamic>;

extension ResultUnwrap<T> on Either<Failure, T> {
  /// For providers: turns `Left` into a thrown [Failure] so it surfaces as
  /// `AsyncError(failure)`, and `Right` into the value.
  T getOrThrow() => fold((failure) => throw failure, (value) => value);
}

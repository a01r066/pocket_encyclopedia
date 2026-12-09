import 'package:dartz/dartz.dart';

import '../../../../core/error/failure_mapper.dart';
import '../../../../core/typedefs/typedefs.dart';
import '../../domain/entities/content_source.dart';
import '../../domain/repositories/content_sources_repository.dart';
import '../datasources/content_sources_remote_datasource.dart';

class ContentSourcesRepositoryImpl implements ContentSourcesRepository {
  ContentSourcesRepositoryImpl(this._remote);

  final ContentSourcesRemoteDataSource _remote;

  @override
  ResultFuture<List<ContentSource>> getContentSources() async {
    try {
      final models = await _remote.getContentSources();
      return Right([for (final m in models) m.toEntity()]);
    } catch (e, st) {
      return Left(mapToFailure(e, st));
    }
  }
}

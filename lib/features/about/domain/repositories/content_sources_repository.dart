import '../../../../core/typedefs/typedefs.dart';
import '../entities/content_source.dart';

abstract interface class ContentSourcesRepository {
  ResultFuture<List<ContentSource>> getContentSources();
}

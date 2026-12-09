import 'package:flutter_cache_manager/flutter_cache_manager.dart';

/// Pictures of downloaded guides, kept apart from the everyday image cache
/// so they aren't evicted while the guide is on the device.
final fieldGuideImageCache = CacheManager(
  Config(
    'fieldGuideImages',
    stalePeriod: const Duration(days: 3650),
    maxNrOfCacheObjects: 5000,
  ),
);

abstract interface class GuideImages {
  Future<void> fetch(String url);
  Future<void> evict(String url);
}

class CacheManagerGuideImages implements GuideImages {
  CacheManagerGuideImages([BaseCacheManager? cache]) : _cache = cache ?? fieldGuideImageCache;

  final BaseCacheManager _cache;

  @override
  Future<void> fetch(String url) => _cache.downloadFile(url);

  @override
  Future<void> evict(String url) => _cache.removeFile(url);
}

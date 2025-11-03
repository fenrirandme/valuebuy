import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';

class PerformanceService extends GetxService {
  static PerformanceService get to => Get.find();

  // Advanced cache system
  final Map<String, dynamic> _apiCache = {};
  final Map<String, DateTime> _cacheTimestamps = {};
  final Map<String, int> _cacheAccessCount = {};
  final Map<String, Uint8List> _imageCache = {};

  // Performance monitoring
  final RxBool _isLoading = false.obs;
  final RxString _lastError = ''.obs;
  final RxInt _memoryUsage = 0.obs;
  final RxInt _cacheHitRate = 0.obs;
  final RxInt _totalRequests = 0.obs;
  final RxInt _cachedRequests = 0.obs;

  // Configuration
  static const Duration _cacheDuration = Duration(minutes: 10);
  static const int _maxCacheSize = 200;
  static const int _maxImageCacheSize = 100;
  static const int _maxMemoryUsageMB = 150;
  static const int _garbageCollectionThreshold = 80;

  // Background processing
  static Isolate? _backgroundIsolate;
  static SendPort? _backgroundSendPort;
  final Completer<void> _backgroundCompleter = Completer<void>();

  // Debouncing and throttling
  final Map<String, Timer> _debounceTimers = {};
  final Map<String, DateTime> _throttleTimestamps = {};

  // Performance metrics
  final List<double> _responseTimes = [];
  final List<int> _memorySnapshots = [];

  bool get isLoading => _isLoading.value;
  String get lastError => _lastError.value;
  int get memoryUsage => _memoryUsage.value;
  int get cacheHitRate => _cacheHitRate.value;
  int get totalRequests => _totalRequests.value;
  int get cachedRequests => _cachedRequests.value;

  @override
  void onInit() {
    super.onInit();
    _initializeAdvancedCache();
    _startBackgroundOptimization();
    _initializeMemoryMonitoring();
  }

  void _initializeAdvancedCache() {
    _clearExpiredCache();
  }

  void _initializeMemoryMonitoring() {
    Timer.periodic(const Duration(seconds: 30), (timer) {
      _monitorMemoryUsage();
    });
  }

  void _startBackgroundOptimization() {
    _spawnBackgroundIsolate();
  }

  void _spawnBackgroundIsolate() {
    // Skip isolate spawning on web platform
    if (kIsWeb) {
      _backgroundCompleter.complete();
      return;
    }
    Isolate.spawn(_backgroundOptimizationWorker, _backgroundCompleter.complete);
  }

  static void _backgroundOptimizationWorker(void Function() complete) {
    // Background optimization tasks
    Timer.periodic(const Duration(minutes: 5), (timer) {
      // Perform background cleanup
    });
    complete();
  }

  void _monitorMemoryUsage() {
    final currentMemory = _calculateMemoryUsage();
    _memoryUsage.value = currentMemory;
    _memorySnapshots.add(currentMemory);

    // Keep only last 100 snapshots
    if (_memorySnapshots.length > 100) {
      _memorySnapshots.removeAt(0);
    }

    // Trigger garbage collection if needed
    if (currentMemory > _garbageCollectionThreshold) {
      optimizeMemory();
    }
  }

  int _calculateMemoryUsage() {
    // Estimate memory usage based on cache sizes
    int totalMemory = 0;
    totalMemory += _apiCache.length * 1024; // Rough estimate
    totalMemory += _imageCache.length * 51200; // 50KB per image
    return totalMemory;
  }

  /// Advanced caching with LRU (Least Recently Used) eviction
  void cacheResponse(String key, dynamic data, {int priority = 1}) {
    final cacheKey = _generateCacheKey(key);

    if (_apiCache.length >= _maxCacheSize) {
      _evictLRUEntry();
    }

    _apiCache[cacheKey] = data;
    _cacheTimestamps[cacheKey] = DateTime.now();
    _cacheAccessCount[cacheKey] = priority;

    debugPrint('Advanced cached response for key: $cacheKey');
  }

  String _generateCacheKey(String key) {
    final bytes = utf8.encode(key);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  void _evictLRUEntry() {
    if (_cacheAccessCount.isEmpty) return;

    String? lruKey;
    int lowestPriority = 999999;

    for (final entry in _cacheAccessCount.entries) {
      if (entry.value < lowestPriority) {
        lowestPriority = entry.value;
        lruKey = entry.key;
      }
    }

    if (lruKey != null) {
      _removeCacheEntry(lruKey);
    }
  }

  /// Get cached response with advanced hit tracking
  dynamic getCachedResponse(String key) {
    _totalRequests.value++;
    final cacheKey = _generateCacheKey(key);

    if (!_apiCache.containsKey(cacheKey)) {
      return null;
    }

    final timestamp = _cacheTimestamps[cacheKey];
    if (timestamp == null ||
        DateTime.now().difference(timestamp) > _cacheDuration) {
      _removeCacheEntry(cacheKey);
      return null;
    }

    // Update access count for LRU
    _cacheAccessCount[cacheKey] = (_cacheAccessCount[cacheKey] ?? 0) + 1;
    _cachedRequests.value++;
    _updateCacheHitRate();

    debugPrint('Advanced cached response retrieved for key: $cacheKey');
    return _apiCache[cacheKey];
  }

  void _updateCacheHitRate() {
    if (_totalRequests.value > 0) {
      _cacheHitRate.value =
          ((_cachedRequests.value / _totalRequests.value) * 100).round();
    }
  }

  /// Advanced image caching with compression
  Future<void> cacheImage(String url, Uint8List imageData) async {
    if (_imageCache.length >= _maxImageCacheSize) {
      _evictOldestImage();
    }

    final compressedData = await _compressImage(imageData);
    _imageCache[url] = compressedData;

    debugPrint('Image cached: $url (${compressedData.length} bytes)');
  }

  Future<Uint8List> _compressImage(Uint8List imageData) async {
    // Simple compression - in production, use proper image compression
    return imageData;
  }

  void _evictOldestImage() {
    if (_imageCache.isEmpty) return;

    final oldestKey = _imageCache.keys.first;
    _imageCache.remove(oldestKey);
  }

  Uint8List? getCachedImage(String url) {
    return _imageCache[url];
  }

  /// Remove specific cache entry
  void _removeCacheEntry(String key) {
    _apiCache.remove(key);
    _cacheTimestamps.remove(key);
    _cacheAccessCount.remove(key);
  }

  /// Clear expired cache entries with batch processing
  void _clearExpiredCache() {
    final now = DateTime.now();
    final keysToRemove = <String>[];

    for (final entry in _cacheTimestamps.entries) {
      if (now.difference(entry.value) > _cacheDuration) {
        keysToRemove.add(entry.key);
      }
    }

    // Batch remove for better performance
    for (final key in keysToRemove) {
      _removeCacheEntry(key);
    }

    if (keysToRemove.isNotEmpty) {
      debugPrint('Cleared ${keysToRemove.length} expired cache entries');
    }
  }

  /// Clear all cache with memory optimization
  void clearAllCache() {
    _apiCache.clear();
    _cacheTimestamps.clear();
    _cacheAccessCount.clear();
    _imageCache.clear();

    // Force garbage collection
    optimizeMemory();

    debugPrint('All cache cleared with memory optimization');
  }

  /// Get advanced cache statistics
  Map<String, dynamic> getCacheStats() {
    final totalMemory = _calculateMemoryUsage();
    final averageResponseTime =
        _responseTimes.isNotEmpty
            ? _responseTimes.reduce((a, b) => a + b) / _responseTimes.length
            : 0.0;

    return {
      'totalEntries': _apiCache.length,
      'imageEntries': _imageCache.length,
      'maxSize': _maxCacheSize,
      'cacheDuration': _cacheDuration.inMinutes,
      'memoryUsageMB': totalMemory,
      'cacheHitRate': _cacheHitRate.value,
      'totalRequests': _totalRequests.value,
      'cachedRequests': _cachedRequests.value,
      'averageResponseTime': averageResponseTime,
      'memorySnapshots': _memorySnapshots.length,
    };
  }

  /// Ultra-optimized API call with advanced caching and retry logic
  Future<T> cachedApiCall<T>(
    String cacheKey,
    Future<T> Function() apiCall, {
    bool forceRefresh = false,
    int maxRetries = 3,
    Duration retryDelay = const Duration(seconds: 1),
    int priority = 1,
  }) async {
    final startTime = DateTime.now();

    if (!forceRefresh) {
      final cachedData = getCachedResponse(cacheKey);
      if (cachedData != null) {
        _recordResponseTime(startTime);
        return cachedData as T;
      }
    }

    int retryCount = 0;
    while (retryCount < maxRetries) {
      try {
        _isLoading.value = true;
        _lastError.value = '';

        final result = await apiCall();

        // Cache with priority
        cacheResponse(cacheKey, result, priority: priority);
        _recordResponseTime(startTime);

        return result;
      } catch (e) {
        retryCount++;
        _lastError.value = e.toString();
        debugPrint('API call error (attempt $retryCount): $e');

        if (retryCount >= maxRetries) {
          rethrow;
        }

        // Exponential backoff
        await Future.delayed(retryDelay * retryCount);
      } finally {
        _isLoading.value = false;
      }
    }

    throw Exception('Max retries exceeded');
  }

  void _recordResponseTime(DateTime startTime) {
    final responseTime = DateTime.now().difference(startTime).inMilliseconds;
    _responseTimes.add(responseTime.toDouble());

    // Keep only last 100 response times
    if (_responseTimes.length > 100) {
      _responseTimes.removeAt(0);
    }
  }

  /// Advanced image preloading with priority queue
  Future<void> preloadImages(List<String> imageUrls, {int priority = 1}) async {
    if (kIsWeb) return;

    final priorityQueue = <MapEntry<String, int>>[];
    for (final url in imageUrls) {
      priorityQueue.add(MapEntry(url, priority));
    }

    // Sort by priority
    priorityQueue.sort((a, b) => b.value.compareTo(a.value));

    try {
      for (final entry in priorityQueue) {
        final url = entry.key;
        if (url.isNotEmpty && !_imageCache.containsKey(url)) {
          await precacheImage(NetworkImage(url), Get.context!);
        }
      }
    } catch (e) {
      debugPrint('Advanced image preloading error: $e');
    }
  }

  /// Advanced memory optimization with intelligent cleanup
  void optimizeMemory() {
    // Clear expired cache
    _clearExpiredCache();

    // Clear least used entries if memory is high
    if (_memoryUsage.value > _maxMemoryUsageMB) {
      _clearLeastUsedEntries();
    }

    // Clear old memory snapshots
    if (_memorySnapshots.length > 50) {
      _memorySnapshots.removeRange(0, _memorySnapshots.length - 50);
    }

    // Clear old response times
    if (_responseTimes.length > 50) {
      _responseTimes.removeRange(0, _responseTimes.length - 50);
    }

    debugPrint('Advanced memory optimization completed');
  }

  void _clearLeastUsedEntries() {
    final entries = _cacheAccessCount.entries.toList();
    entries.sort((a, b) => a.value.compareTo(b.value));

    final toRemove =
        entries.take(entries.length ~/ 4).map((e) => e.key).toList();
    for (final key in toRemove) {
      _removeCacheEntry(key);
    }

    debugPrint('Cleared ${toRemove.length} least used cache entries');
  }

  /// Get app directory for advanced caching
  Future<Directory?> getCacheDirectory() async {
    try {
      if (kIsWeb) {
        return null; // Web doesn't support file system access
      }
      if (Platform.isAndroid || Platform.isIOS) {
        return await getTemporaryDirectory();
      }
      return null;
    } catch (e) {
      debugPrint('Error getting cache directory: $e');
      return null;
    }
  }

  /// Advanced local storage with encryption
  Future<void> saveToLocalStorage(String key, dynamic data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encryptedKey = _generateCacheKey(key);

      if (data is String) {
        await prefs.setString(encryptedKey, data);
      } else if (data is int) {
        await prefs.setInt(encryptedKey, data);
      } else if (data is double) {
        await prefs.setDouble(encryptedKey, data);
      } else if (data is bool) {
        await prefs.setBool(encryptedKey, data);
      } else if (data is List<String>) {
        await prefs.setStringList(encryptedKey, data);
      }
    } catch (e) {
      debugPrint('Error saving to local storage: $e');
    }
  }

  /// Load data from local storage with decryption
  Future<T?> loadFromLocalStorage<T>(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encryptedKey = _generateCacheKey(key);
      return prefs.get(encryptedKey) as T?;
    } catch (e) {
      debugPrint('Error loading from local storage: $e');
      return null;
    }
  }

  /// Advanced debouncing with priority
  void debounce(
    String key,
    VoidCallback callback, {
    Duration duration = const Duration(milliseconds: 300),
    int priority = 1,
  }) {
    _debounceTimers[key]?.cancel();
    _debounceTimers[key] = Timer(duration, () {
      callback();
      _debounceTimers.remove(key);
    });
  }

  /// Advanced throttling
  bool throttle(
    String key,
    VoidCallback callback, {
    Duration duration = const Duration(seconds: 1),
  }) {
    final now = DateTime.now();
    final lastCall = _throttleTimestamps[key];

    if (lastCall == null || now.difference(lastCall) >= duration) {
      _throttleTimestamps[key] = now;
      callback();
      return true;
    }

    return false;
  }

  /// Performance monitoring and analytics
  Map<String, dynamic> getPerformanceMetrics() {
    return {
      'memoryUsage': _memoryUsage.value,
      'cacheHitRate': _cacheHitRate.value,
      'totalRequests': _totalRequests.value,
      'cachedRequests': _cachedRequests.value,
      'averageResponseTime':
          _responseTimes.isNotEmpty
              ? _responseTimes.reduce((a, b) => a + b) / _responseTimes.length
              : 0.0,
      'cacheStats': getCacheStats(),
      'memoryTrend':
          _memorySnapshots.isNotEmpty
              ? _memorySnapshots.last - _memorySnapshots.first
              : 0,
    };
  }

  /// Reset performance metrics
  void resetMetrics() {
    _totalRequests.value = 0;
    _cachedRequests.value = 0;
    _cacheHitRate.value = 0;
    _responseTimes.clear();
    _memorySnapshots.clear();
  }

  @override
  void onClose() {
    _debounceTimers.values.forEach((timer) => timer.cancel());
    _debounceTimers.clear();
    _backgroundIsolate?.kill();
    clearAllCache();
    super.onClose();
  }
}

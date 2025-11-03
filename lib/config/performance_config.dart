class PerformanceConfig {
  // Cache settings
  static const int maxCacheSize = 100;
  static const int cacheDurationMinutes = 5;
  static const int imageCacheSize = 50;

  // API settings
  static const int apiTimeoutSeconds = 30;
  static const int maxRetries = 3;
  static const int retryDelayMs = 1000;

  // UI settings
  static const int animationDurationMs = 300;
  static const int debounceDelayMs = 300;
  static const int scrollCacheExtent = 1000;

  // Image settings
  static const int imageMaxWidth = 300;
  static const int imageMaxHeight = 300;
  static const int imageQuality = 85;

  // Memory settings
  static const int maxMemoryUsageMB = 100;
  static const int garbageCollectionThreshold = 50;

  // Network settings
  static const bool enableCompression = true;
  static const int connectionTimeoutMs = 10000;
  static const int receiveTimeoutMs = 30000;

  // Debug settings
  static const bool enablePerformanceLogging = false;
  static const bool enableMemoryProfiling = false;
  static const bool enableNetworkLogging = false;
}

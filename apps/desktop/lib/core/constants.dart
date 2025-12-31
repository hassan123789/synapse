/// Application-wide constants
library;

/// Notification-related constants
abstract final class NotificationConstants {
  /// Delay before batching multiple notifications together
  static const batchDelay = Duration(milliseconds: 800);

  /// Maximum length of notification body text
  static const maxBodyLength = 150;
}

/// File watcher constants
abstract final class WatcherConstants {
  /// File extensions to watch
  static const watchedExtensions = ['.json'];

  /// Debounce delay for file changes
  static const debounceDelay = Duration(milliseconds: 500);
}

/// UI constants
abstract final class UIConstants {
  /// Default grid max cross axis extent for memo cards
  static const double memoCardMaxWidth = 300;

  /// Grid spacing
  static const double gridSpacing = 16;

  /// Card aspect ratio
  static const double cardAspectRatio = 1.1;
}

/// Search constants
abstract final class SearchConstants {
  /// Minimum characters before search is triggered
  static const int minQueryLength = 2;

  /// Debounce delay for search input
  static const searchDebounce = Duration(milliseconds: 300);
}

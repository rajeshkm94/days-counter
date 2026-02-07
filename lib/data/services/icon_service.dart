import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Icon types available for the app
enum AppIconType {
  defaultIcon,
  republicDay,
  independenceDay,
}

/// Service for managing dynamic app icon based on special dates
class IconService {
  static const _channel = MethodChannel('com.dayscounter.days_counter/icon');

  /// Check if current date falls within Republic Day week (Jan 22-28)
  static bool isRepublicDayWeek() {
    final now = DateTime.now();
    return now.month == 1 && now.day >= 22 && now.day <= 28;
  }

  /// Check if current date falls within Independence Day week (Aug 11-17)
  static bool isIndependenceDayWeek() {
    final now = DateTime.now();
    return now.month == 8 && now.day >= 11 && now.day <= 17;
  }

  /// Get the appropriate icon type for current date
  static AppIconType getCurrentIconType() {
    if (isRepublicDayWeek()) {
      return AppIconType.republicDay;
    } else if (isIndependenceDayWeek()) {
      return AppIconType.independenceDay;
    }
    return AppIconType.defaultIcon;
  }

  /// Update the app icon based on current date
  /// Call this on app startup
  static Future<void> updateIconIfNeeded() async {
    try {
      // Only works on Android
      if (defaultTargetPlatform != TargetPlatform.android) {
        return;
      }

      final targetIcon = getCurrentIconType();
      final currentIcon = await getCurrentIcon();

      // Only change if different
      if (currentIcon != targetIcon) {
        await setAppIcon(targetIcon);
        debugPrint('App icon changed to: $targetIcon');
      }
    } catch (e) {
      debugPrint('Failed to update app icon: $e');
    }
  }

  /// Get the current active icon
  static Future<AppIconType> getCurrentIcon() async {
    try {
      final result = await _channel.invokeMethod<String>('getCurrentIcon');
      switch (result) {
        case 'republic':
          return AppIconType.republicDay;
        case 'independence':
          return AppIconType.independenceDay;
        default:
          return AppIconType.defaultIcon;
      }
    } catch (e) {
      return AppIconType.defaultIcon;
    }
  }

  /// Set the app icon
  static Future<void> setAppIcon(AppIconType iconType) async {
    try {
      String? iconName;
      switch (iconType) {
        case AppIconType.republicDay:
          iconName = 'republic';
          break;
        case AppIconType.independenceDay:
          iconName = 'independence';
          break;
        case AppIconType.defaultIcon:
          iconName = null;
          break;
      }
      
      await _channel.invokeMethod('setIcon', {'iconName': iconName});
    } catch (e) {
      debugPrint('Error setting app icon: $e');
    }
  }

  /// Force set a specific icon (for testing)
  static Future<void> forceSetIcon(AppIconType iconType) async {
    await setAppIcon(iconType);
  }

  /// Get icon type name for display
  static String getIconTypeName(AppIconType type) {
    switch (type) {
      case AppIconType.defaultIcon:
        return 'Default';
      case AppIconType.republicDay:
        return 'Republic Day (Jan 26)';
      case AppIconType.independenceDay:
        return 'Independence Day (Aug 15)';
    }
  }
}

import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Service for managing premium/paid features
class PurchaseService extends ChangeNotifier {
  static const String _boxName = 'settings';
  static const String _isPremiumKey = 'isPremium';

  /// Maximum number of events allowed in free version
  static const int freeEventLimit = 2;

  Box? _box;
  bool _isPremium = false;

  bool get isPremium => _isPremium;

  PurchaseService() {
    _init();
  }

  Future<void> _init() async {
    _box = Hive.box(_boxName);
    _loadPurchaseStatus();
  }

  void _loadPurchaseStatus() {
    if (_box != null) {
      _isPremium = _box!.get(_isPremiumKey, defaultValue: false) as bool;
      notifyListeners();
    }
  }

  /// Check if user can add more events
  bool canAddEvent(int currentEventCount) {
    if (_isPremium) {
      return true;
    }
    return currentEventCount < freeEventLimit;
  }

  /// Get remaining event slots for free users
  int getRemainingSlots(int currentEventCount) {
    if (_isPremium) {
      return -1; // Unlimited
    }
    return (freeEventLimit - currentEventCount).clamp(0, freeEventLimit);
  }

  /// Purchase premium (for now, this is a simple toggle)
  /// In a real app, this would integrate with in-app purchases
  Future<void> purchasePremium() async {
    _isPremium = true;
    await _box?.put(_isPremiumKey, true);
    notifyListeners();
  }

  /// Restore purchase (for real implementation, verify with store)
  Future<bool> restorePurchase() async {
    // In a real app, you would verify the purchase with the store
    // For now, just check the local storage
    final restored =
        _box?.get(_isPremiumKey, defaultValue: false) as bool? ?? false;
    if (restored) {
      _isPremium = true;
      notifyListeners();
    }
    return restored;
  }

  /// Reset to free version (for testing purposes)
  Future<void> resetToFree() async {
    _isPremium = false;
    await _box?.put(_isPremiumKey, false);
    notifyListeners();
  }
}

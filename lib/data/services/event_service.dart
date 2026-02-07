import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

import '../models/event_model.dart';

/// Sorting options for events
enum SortOption {
  titleAZ,
  titleZA,
  dateAsc,
  dateDesc,
  dateAddedAsc,
  dateAddedDesc,
}

/// Service for managing events with Hive persistence
class EventService extends ChangeNotifier {
  static const String _boxName = 'events';
  final Uuid _uuid = const Uuid();
  
  Box<EventModel>? _box;
  List<EventModel> _events = [];
  SortOption _currentSort = SortOption.dateAddedDesc;

  List<EventModel> get events => _events;
  SortOption get currentSort => _currentSort;

  EventService() {
    _init();
  }

  Future<void> _init() async {
    _box = Hive.box<EventModel>(_boxName);
    _loadEvents();
  }

  void _loadEvents() {
    if (_box != null) {
      _events = _box!.values.toList();
      _sortEvents();
      notifyListeners();
    }
  }

  /// Add a new event
  Future<EventModel> addEvent({
    required String title,
    required DateTime date,
    String? description,
    required int color,
    bool showYears = true,
    bool showMonths = true,
    bool showWeeks = false,
    bool showDays = true,
  }) async {
    final event = EventModel(
      id: _uuid.v4(),
      title: title,
      date: date,
      description: description,
      color: color,
      createdAt: DateTime.now(),
      showYears: showYears,
      showMonths: showMonths,
      showWeeks: showWeeks,
      showDays: showDays,
    );
    
    await _box?.put(event.id, event);
    _events.add(event);
    _sortEvents();
    notifyListeners();
    
    return event;
  }

  /// Update an existing event
  Future<void> updateEvent(EventModel event) async {
    await _box?.put(event.id, event);
    final index = _events.indexWhere((e) => e.id == event.id);
    if (index != -1) {
      _events[index] = event;
      _sortEvents();
      notifyListeners();
    }
  }

  /// Delete an event
  Future<void> deleteEvent(String id) async {
    await _box?.delete(id);
    _events.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  /// Get event by ID
  EventModel? getEventById(String id) {
    try {
      return _events.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Set sorting option
  void setSortOption(SortOption option) {
    _currentSort = option;
    _sortEvents();
    notifyListeners();
  }

  void _sortEvents() {
    switch (_currentSort) {
      case SortOption.titleAZ:
        _events.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
        break;
      case SortOption.titleZA:
        _events.sort((a, b) => b.title.toLowerCase().compareTo(a.title.toLowerCase()));
        break;
      case SortOption.dateAsc:
        _events.sort((a, b) => a.date.compareTo(b.date));
        break;
      case SortOption.dateDesc:
        _events.sort((a, b) => b.date.compareTo(a.date));
        break;
      case SortOption.dateAddedAsc:
        _events.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        break;
      case SortOption.dateAddedDesc:
        _events.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
    }
  }

  /// Export all events to JSON list
  List<Map<String, dynamic>> exportToJson() {
    return _events.map((e) => e.toJson()).toList();
  }

  /// Import events from JSON list
  Future<int> importFromJson(List<dynamic> jsonList) async {
    int imported = 0;
    for (var json in jsonList) {
      try {
        final event = EventModel.fromJson(json as Map<String, dynamic>);
        // Check if event already exists
        if (_box?.get(event.id) == null) {
          await _box?.put(event.id, event);
          _events.add(event);
          imported++;
        }
      } catch (e) {
        // Skip invalid entries
        debugPrint('Failed to import event: $e');
      }
    }
    _sortEvents();
    notifyListeners();
    return imported;
  }

  /// Clear all events
  Future<void> clearAllEvents() async {
    await _box?.clear();
    _events.clear();
    notifyListeners();
  }
}

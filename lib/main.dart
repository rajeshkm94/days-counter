import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'data/models/event_model.dart';
import 'data/services/event_service.dart';
import 'data/services/icon_service.dart';
import 'data/services/purchase_service.dart';
import 'data/services/settings_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();

  // Register Hive adapters
  Hive.registerAdapter(EventModelAdapter());

  // Open Hive boxes
  await Hive.openBox<EventModel>('events');
  await Hive.openBox('settings');

  // Update app icon based on current date (Republic Day / Independence Day weeks)
  IconService.updateIconIfNeeded();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => EventService()),
        ChangeNotifierProvider(create: (_) => SettingsService()),
        ChangeNotifierProvider(create: (_) => PurchaseService()),
      ],
      child: const DaysCounterApp(),
    ),
  );
}

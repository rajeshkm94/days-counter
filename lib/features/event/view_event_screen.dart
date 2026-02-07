import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_calculator.dart';
import '../../data/models/event_model.dart';
import '../../data/services/event_service.dart';
import '../../data/services/settings_service.dart';
import '../../widgets/color_picker_dialog.dart';
import 'add_event_screen.dart';

/// Screen for viewing event details with live unit toggles
class ViewEventScreen extends StatefulWidget {
  final String eventId;

  const ViewEventScreen({super.key, required this.eventId});

  @override
  State<ViewEventScreen> createState() => _ViewEventScreenState();
}

class _ViewEventScreenState extends State<ViewEventScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final eventService = context.watch<EventService>();
    final settings = context.watch<SettingsService>();
    
    final event = eventService.getEventById(widget.eventId);
    
    if (event == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Event not found')),
        body: const Center(child: Text('This event has been deleted.')),
      );
    }

    final eventColor = Color(event.color);
    
    // Calculate time difference
    final timeCount = DateCalculator.formatDifference(
      eventDate: event.date,
      showYears: event.showYears,
      showMonths: event.showMonths,
      showWeeks: event.showWeeks,
      showDays: event.showDays,
    );
    
    final timeUnits = DateCalculator.getUnitLabels(
      eventDate: event.date,
      showYears: event.showYears,
      showMonths: event.showMonths,
      showWeeks: event.showWeeks,
      showDays: event.showDays,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('View event'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _editEvent(context, event),
            tooltip: 'Edit event',
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _deleteEvent(context, eventService, event),
            tooltip: 'Delete event',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Large event card
          Card(
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Color indicator strip
                  Container(
                    width: 8,
                    decoration: BoxDecoration(
                      color: eventColor,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(16),
                        bottomLeft: Radius.circular(16),
                      ),
                    ),
                  ),
                  
                  // Event details
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Title with color
                          Text(
                            event.title,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: eventColor,
                            ),
                          ),
                          const SizedBox(height: 8),
                          
                          // Date
                          Row(
                            children: [
                              Icon(
                                Icons.calendar_today,
                                size: 16,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                DateFormat(settings.dateFormat).format(event.date),
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          
                          // Status and count
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              // Status badge
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: event.isPassed 
                                    ? Colors.red.withValues(alpha: 0.15) 
                                    : Colors.green.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  event.status,
                                  style: TextStyle(
                                    color: event.isPassed ? Colors.red : Colors.green,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              
                              // Time count
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    timeCount,
                                    style: TextStyle(
                                      color: eventColor,
                                      fontSize: 48,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    timeUnits,
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Description card (if exists)
          if (event.description != null && event.description!.isNotEmpty) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Description',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      event.description!,
                      style: theme.textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
            ),
          ],
          
          const SizedBox(height: 24),
          
          // Unit toggles
          Text(
            'Display units',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          
          Card(
            child: Column(
              children: [
                CheckboxListTile(
                  title: const Text('Years'),
                  value: event.showYears,
                  onChanged: (value) => _updateUnit(context, event, showYears: value),
                  activeColor: eventColor,
                ),
                CheckboxListTile(
                  title: const Text('Months'),
                  value: event.showMonths,
                  onChanged: (value) => _updateUnit(context, event, showMonths: value),
                  activeColor: eventColor,
                ),
                CheckboxListTile(
                  title: const Text('Weeks'),
                  value: event.showWeeks,
                  onChanged: (value) => _updateUnit(context, event, showWeeks: value),
                  activeColor: eventColor,
                ),
                CheckboxListTile(
                  title: const Text('Days'),
                  value: event.showDays,
                  onChanged: (value) => _updateUnit(context, event, showDays: value),
                  activeColor: eventColor,
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Color selection
          Text(
            'Color',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Preset colors
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: AppTheme.eventColors.map((color) {
                        final isSelected = color.toARGB32() == event.color;
                        return GestureDetector(
                          onTap: () => _updateColor(context, event, color),
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: isSelected
                                  ? Border.all(
                                      color: theme.colorScheme.onSurface,
                                      width: 3,
                                    )
                                  : null,
                            ),
                            child: isSelected
                                ? Icon(
                                    Icons.check,
                                    color: color.computeLuminance() > 0.5
                                        ? Colors.black
                                        : Colors.white,
                                    size: 18,
                                  )
                                : null,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  
                  // Advanced color picker button
                  IconButton(
                    onPressed: () => _openColorPicker(context, event),
                    icon: const Icon(Icons.palette),
                    tooltip: 'More colors',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _updateUnit(
    BuildContext context,
    EventModel event, {
    bool? showYears,
    bool? showMonths,
    bool? showWeeks,
    bool? showDays,
  }) {
    final eventService = context.read<EventService>();
    final updated = event.copyWith(
      showYears: showYears ?? event.showYears,
      showMonths: showMonths ?? event.showMonths,
      showWeeks: showWeeks ?? event.showWeeks,
      showDays: showDays ?? event.showDays,
    );
    eventService.updateEvent(updated);
  }

  void _updateColor(BuildContext context, EventModel event, Color color) {
    final eventService = context.read<EventService>();
    final updated = event.copyWith(color: color.toARGB32());
    eventService.updateEvent(updated);
  }

  Future<void> _openColorPicker(BuildContext context, EventModel event) async {
    final eventService = context.read<EventService>();
    final color = await showColorPickerDialog(
      context,
      initialColor: Color(event.color),
    );
    
    if (color != null && context.mounted) {
      final updated = event.copyWith(color: color.toARGB32());
      eventService.updateEvent(updated);
    }
  }

  void _editEvent(BuildContext context, EventModel event) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEventScreen(event: event),
      ),
    );
  }

  void _deleteEvent(
    BuildContext context,
    EventService eventService,
    EventModel event,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete event?'),
        content: Text('Are you sure you want to delete "${event.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              eventService.deleteEvent(event.id);
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Go back to home
            },
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

// AppTheme not currently used but kept for future color customization
import '../../data/models/event_model.dart';
import '../../data/services/event_service.dart';
import '../../data/services/purchase_service.dart';
import '../../data/services/settings_service.dart';
import '../../widgets/event_card.dart';
import '../event/add_event_screen.dart';
import '../event/view_event_screen.dart';
import '../settings/settings_screen.dart';
import '../upgrade/upgrade_dialog.dart';

/// Home screen displaying the list of events
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = context.watch<SettingsService>();
    final eventService = context.watch<EventService>();
    final purchaseService = context.watch<PurchaseService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Days Counter'),
        actions: [
          // Sort button
          IconButton(
            icon: const Icon(Icons.sort),
            onPressed: () => _showSortDialog(context, eventService),
            tooltip: 'Sort events',
          ),
          // Settings button
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
            tooltip: 'Settings',
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Today's date header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'Today: ${DateFormat(settings.dateFormat).format(DateTime.now())}',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),

          // Free version banner
          if (!purchaseService.isPremium)
            _buildFreeBanner(context, eventService, purchaseService),

          // Event list
          Expanded(
            child: eventService.events.isEmpty
                ? _buildEmptyState(context)
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 80),
                    itemCount: eventService.events.length,
                    itemBuilder: (context, index) {
                      final event = eventService.events[index];
                      return EventCard(
                        event: event,
                        onTap: () => _openEventDetail(context, event),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () =>
            _handleAddEvent(context, eventService, purchaseService),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildFreeBanner(
    BuildContext context,
    EventService eventService,
    PurchaseService purchaseService,
  ) {
    final theme = Theme.of(context);
    final remaining = purchaseService.getRemainingSlots(
      eventService.events.length,
    );
    final isLimitReached = remaining == 0;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isLimitReached
            ? Colors.orange.withValues(alpha: 0.15)
            : theme.colorScheme.primaryContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isLimitReached
              ? Colors.orange.withValues(alpha: 0.3)
              : theme.colorScheme.primary.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isLimitReached ? Icons.warning_amber_rounded : Icons.info_outline,
            size: 18,
            color: isLimitReached
                ? Colors.orange[700]
                : theme.colorScheme.primary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              isLimitReached
                  ? 'Event limit reached'
                  : 'Free version: $remaining/${PurchaseService.freeEventLimit} events remaining',
              style: theme.textTheme.bodySmall?.copyWith(
                color: isLimitReached
                    ? Colors.orange[800]
                    : theme.colorScheme.onPrimaryContainer,
              ),
            ),
          ),
          TextButton(
            onPressed: () => UpgradeDialog.show(context),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              'Upgrade',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isLimitReached ? Colors.orange[700] : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.event_available,
            size: 64,
            color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'No events yet',
            style: theme.textTheme.titleLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap + to add your first event',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }

  void _openEventDetail(BuildContext context, EventModel event) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ViewEventScreen(eventId: event.id),
      ),
    );
  }

  void _handleAddEvent(
    BuildContext context,
    EventService eventService,
    PurchaseService purchaseService,
  ) async {
    if (purchaseService.canAddEvent(eventService.events.length)) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const AddEventScreen()),
      );
    } else {
      // Show upgrade dialog
      await UpgradeDialog.show(context);
    }
  }

  void _showSortDialog(BuildContext context, EventService eventService) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sort by'),
        content: RadioGroup<SortOption>(
          groupValue: eventService.currentSort,
          onChanged: (value) {
            if (value != null) {
              eventService.setSortOption(value);
              Navigator.pop(context);
            }
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildSortOption(
                context,
                eventService,
                'Title (A - Z)',
                SortOption.titleAZ,
              ),
              _buildSortOption(
                context,
                eventService,
                'Title (Z - A)',
                SortOption.titleZA,
              ),
              const Divider(),
              _buildSortOption(
                context,
                eventService,
                'Date (ascending)',
                SortOption.dateAsc,
              ),
              _buildSortOption(
                context,
                eventService,
                'Date (descending)',
                SortOption.dateDesc,
              ),
              const Divider(),
              _buildSortOption(
                context,
                eventService,
                'Date added (ascending)',
                SortOption.dateAddedAsc,
              ),
              _buildSortOption(
                context,
                eventService,
                'Date added (descending)',
                SortOption.dateAddedDesc,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSortOption(
    BuildContext context,
    EventService eventService,
    String title,
    SortOption option,
  ) {
    final isSelected = eventService.currentSort == option;

    return ListTile(
      title: Text(title),
      leading: Radio<SortOption>(value: option),
      onTap: () {
        eventService.setSortOption(option);
        Navigator.pop(context);
      },
      selected: isSelected,
    );
  }
}

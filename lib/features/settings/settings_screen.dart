import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/services/event_service.dart';
import '../../data/services/icon_service.dart';
import '../../data/services/purchase_service.dart';
import '../../data/services/settings_service.dart';
import '../upgrade/upgrade_dialog.dart';

/// Settings screen with backup, restore, themes, and preferences
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = context.watch<SettingsService>();
    final purchaseService = context.watch<PurchaseService>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          // Premium section
          _buildPremiumSection(context, theme, purchaseService),

          const Divider(),

          // Backup section
          _buildSectionHeader(theme, 'Backup'),

          ListTile(
            leading: const Icon(Icons.upload_file),
            title: const Text('Upload all events to a file'),
            subtitle: const Text('Export events as JSON'),
            onTap: () => _exportEvents(context),
          ),

          ListTile(
            leading: const Icon(Icons.download),
            title: const Text('Download events from file'),
            subtitle: const Text('Import events from JSON'),
            onTap: () => _importEvents(context),
          ),

          const Divider(),

          // Interface section
          _buildSectionHeader(theme, 'Interface'),

          SwitchListTile(
            secondary: const Icon(Icons.circle_outlined),
            title: const Text('Primary round button'),
            value: settings.primaryRoundButton,
            onChanged: (value) => settings.setPrimaryRoundButton(value),
          ),

          SwitchListTile(
            secondary: const Icon(Icons.dark_mode),
            title: const Text('Dark Theme'),
            value: settings.isDarkTheme,
            onChanged: settings.isSystemTheme
                ? null
                : (value) => settings.setThemeMode(
                    value ? ThemeMode.dark : ThemeMode.light,
                  ),
          ),

          SwitchListTile(
            secondary: const Icon(Icons.brightness_auto),
            title: const Text('System Theme'),
            subtitle: const Text('Follow system settings'),
            value: settings.isSystemTheme,
            onChanged: (value) => settings.setThemeMode(
              value ? ThemeMode.system : ThemeMode.light,
            ),
          ),

          ListTile(
            leading: const Icon(Icons.date_range),
            title: const Text('Date display format'),
            subtitle: Text(settings.dateFormat),
            onTap: () => _showDateFormatDialog(context, settings),
          ),

          ListTile(
            leading: const Icon(Icons.apps),
            title: const Text('App Icon'),
            subtitle: const Text('Preview different icon styles'),
            onTap: () => _showIconPickerDialog(context),
          ),

          const Divider(),

          // Support section
          _buildSectionHeader(theme, 'Support'),

          ListTile(
            leading: const Icon(Icons.star_outline),
            title: const Text('Rate App'),
            subtitle: const Text('Share your feedback'),
            onTap: () => _rateApp(),
          ),

          ListTile(
            leading: const Icon(Icons.favorite_outline),
            title: const Text('Donate'),
            subtitle: const Text('Support the developer'),
            onTap: () => _donate(context),
          ),

          const Divider(),

          // About section
          _buildSectionHeader(theme, 'About'),

          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Days Counter'),
            subtitle: const Text('Version 1.0.0'),
          ),

          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('Privacy Policy'),
            onTap: () => _showPrivacyPolicy(context),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumSection(
    BuildContext context,
    ThemeData theme,
    PurchaseService purchaseService,
  ) {
    if (purchaseService.isPremium) {
      return Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.amber[600]!, Colors.orange[400]!],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.workspace_premium, color: Colors.white, size: 32),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Premium Active',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Unlimited events unlocked',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.check_circle, color: Colors.white),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.workspace_premium, color: Colors.amber[700]),
              const SizedBox(width: 8),
              Text(
                'Free Version',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Limited to ${PurchaseService.freeEventLimit} events. Upgrade for unlimited access.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => UpgradeDialog.show(context),
                  icon: const Icon(Icons.workspace_premium),
                  label: const Text('Upgrade to Premium'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: () async {
                final restored = await purchaseService.restorePurchase();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        restored
                            ? 'Purchase restored successfully!'
                            : 'No purchase found to restore',
                      ),
                      backgroundColor: restored ? Colors.green : Colors.orange,
                    ),
                  );
                }
              },
              child: const Text('Restore Purchase'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(ThemeData theme, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Future<void> _exportEvents(BuildContext context) async {
    final eventService = context.read<EventService>();
    final scaffold = ScaffoldMessenger.of(context);

    try {
      final events = eventService.exportToJson();
      final jsonString = const JsonEncoder.withIndent('  ').convert({
        'version': 1,
        'exportDate': DateTime.now().toIso8601String(),
        'events': events,
      });

      // Get temp directory
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/days_counter_backup.json');
      await file.writeAsString(jsonString);

      // Share the file
      await Share.shareXFiles([
        XFile(file.path),
      ], subject: 'Days Counter Backup');

      scaffold.showSnackBar(
        SnackBar(
          content: Text('Exported ${events.length} events'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      scaffold.showSnackBar(
        SnackBar(
          content: Text('Export failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _importEvents(BuildContext context) async {
    final eventService = context.read<EventService>();
    final scaffold = ScaffoldMessenger.of(context);

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (result == null || result.files.isEmpty) {
        return;
      }

      final file = File(result.files.first.path!);
      final jsonString = await file.readAsString();
      final data = jsonDecode(jsonString);

      List<dynamic> events;
      if (data is Map && data.containsKey('events')) {
        events = data['events'] as List;
      } else if (data is List) {
        events = data;
      } else {
        throw Exception('Invalid backup file format');
      }

      final imported = await eventService.importFromJson(events);

      scaffold.showSnackBar(
        SnackBar(
          content: Text('Imported $imported events'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      scaffold.showSnackBar(
        SnackBar(
          content: Text('Import failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showDateFormatDialog(BuildContext context, SettingsService settings) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Date display format'),
        content: RadioGroup<String>(
          groupValue: settings.dateFormat,
          onChanged: (value) {
            if (value != null) {
              settings.setDateFormat(value);
              Navigator.pop(context);
            }
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: SettingsService.dateFormats.map((format) {
              return ListTile(
                title: Text(_formatExample(format)),
                subtitle: Text(format),
                leading: Radio<String>(value: format),
                onTap: () {
                  settings.setDateFormat(format);
                  Navigator.pop(context);
                },
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  String _formatExample(String format) {
    switch (format) {
      case 'MMM d, yyyy':
        return 'Jan 20, 2026';
      case 'd MMM yyyy':
        return '20 Jan 2026';
      case 'MM/dd/yyyy':
        return '01/20/2026';
      case 'dd/MM/yyyy':
        return '20/01/2026';
      case 'yyyy-MM-dd':
        return '2026-01-20';
      default:
        return format;
    }
  }

  void _showIconPickerDialog(BuildContext context) async {
    final scaffold = ScaffoldMessenger.of(context);
    final currentIcon = await IconService.getCurrentIcon();

    if (!context.mounted) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('App Icon'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'The app automatically changes its icon during special weeks. '
              'You can also preview different icons here.',
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 16),

            // Default icon
            _buildIconOption(
              context: context,
              icon: Icons.hourglass_empty,
              color: Colors.orange,
              title: 'Default',
              subtitle: 'Hourglass design',
              isSelected: currentIcon == AppIconType.defaultIcon,
              onTap: () async {
                await IconService.forceSetIcon(AppIconType.defaultIcon);
                if (context.mounted) Navigator.pop(context);
                scaffold.showSnackBar(
                  const SnackBar(
                    content: Text('Default icon set'),
                    backgroundColor: Colors.orange,
                  ),
                );
              },
            ),

            const Divider(),

            // Republic Day icon
            _buildIconOption(
              context: context,
              icon: Icons.flag,
              color: Colors.green,
              title: 'Republic Day',
              subtitle: 'Jan 22-28 (tricolor theme)',
              isSelected: currentIcon == AppIconType.republicDay,
              onTap: () async {
                await IconService.forceSetIcon(AppIconType.republicDay);
                if (context.mounted) Navigator.pop(context);
                scaffold.showSnackBar(
                  const SnackBar(
                    content: Text('Republic Day icon set 🇮🇳'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
            ),

            const Divider(),

            // Independence Day icon
            _buildIconOption(
              context: context,
              icon: Icons.celebration,
              color: Colors.deepOrange,
              title: 'Independence Day',
              subtitle: 'Aug 11-17 (festive theme)',
              isSelected: currentIcon == AppIconType.independenceDay,
              onTap: () async {
                await IconService.forceSetIcon(AppIconType.independenceDay);
                if (context.mounted) Navigator.pop(context);
                scaffold.showSnackBar(
                  const SnackBar(
                    content: Text('Independence Day icon set 🇮🇳'),
                    backgroundColor: Colors.deepOrange,
                  ),
                );
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          FilledButton(
            onPressed: () async {
              // Reset to auto mode
              await IconService.updateIconIfNeeded();
              if (context.mounted) Navigator.pop(context);
              scaffold.showSnackBar(
                const SnackBar(
                  content: Text('Icon set to auto mode'),
                  backgroundColor: Colors.blue,
                ),
              );
            },
            child: const Text('Auto'),
          ),
        ],
      ),
    );
  }

  Widget _buildIconOption({
    required BuildContext context,
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);

    return ListTile(
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: color),
      ),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: isSelected
          ? Icon(Icons.check_circle, color: theme.colorScheme.primary)
          : null,
      onTap: onTap,
    );
  }

  void _rateApp() async {
    // Note: Replace with actual Play Store URL when app is published
    final url = Uri.parse(
      'https://play.google.com/store/apps/details?id=com.dayscounter.days_counter',
    );
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  void _donate(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Support Days Counter'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Thank you for using Days Counter!',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 12),
            Text(
              'This app is completely free, ad-free, and respects your privacy. '
              'If you find it useful, please consider leaving a positive review '
              'on the Play Store.',
            ),
            SizedBox(height: 12),
            Text('Your support helps keep this app maintained and improved!'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              _rateApp();
            },
            child: const Text('Rate App'),
          ),
        ],
      ),
    );
  }

  void _showPrivacyPolicy(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Privacy Policy'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Data Collection',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                'Days Counter does NOT collect any personal data. '
                'All your events and settings are stored locally on your device only.',
              ),
              SizedBox(height: 16),
              Text(
                'Data Storage',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                '• All event data is stored locally on your device\n'
                '• No data is sent to any server\n'
                '• No analytics or tracking is performed\n'
                '• No third-party services are used',
              ),
              SizedBox(height: 16),
              Text(
                'Permissions',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                '• Storage: Only used for backup/restore feature when you explicitly request it',
              ),
              SizedBox(height: 16),
              Text('Contact', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text(
                'If you have any questions about this privacy policy, '
                'please contact us through the app store listing.',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/services/purchase_service.dart';

/// Dialog to prompt users to upgrade to premium
class UpgradeDialog extends StatelessWidget {
  const UpgradeDialog({super.key});

  static Future<bool?> show(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) => const UpgradeDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.workspace_premium, color: Colors.amber[700]),
          const SizedBox(width: 8),
          const Text('Upgrade to Premium'),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'You\'ve reached the limit of ${PurchaseService.freeEventLimit} events in the free version.',
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          Text(
            'Upgrade to Premium to unlock:',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          _buildFeatureItem(Icons.all_inclusive, 'Unlimited events'),
          _buildFeatureItem(Icons.support, 'Priority support'),
          _buildFeatureItem(Icons.favorite, 'Support development'),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Maybe Later'),
        ),
        FilledButton.icon(
          onPressed: () async {
            final purchaseService = context.read<PurchaseService>();
            await purchaseService.purchasePremium();
            if (context.mounted) {
              Navigator.pop(context, true);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('🎉 Thank you for upgrading to Premium!'),
                  backgroundColor: Colors.green,
                ),
              );
            }
          },
          icon: const Icon(Icons.workspace_premium),
          label: const Text('Upgrade Now'),
        ),
      ],
    );
  }

  Widget _buildFeatureItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.green),
          const SizedBox(width: 8),
          Text(text),
        ],
      ),
    );
  }
}

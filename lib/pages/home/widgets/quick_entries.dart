import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';

class QuickEntries extends StatelessWidget {
  final VoidCallback onUpgradePaths;
  final VoidCallback onNotes;
  final VoidCallback onRates;
  final VoidCallback onHelp;

  const QuickEntries({
    super.key,
    required this.onUpgradePaths,
    required this.onNotes,
    required this.onRates,
    required this.onHelp,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          _entry(Icons.route, '升级路径', onUpgradePaths),
          const SizedBox(width: 8),
          _entry(Icons.info_outline, '注意事项', onNotes),
          const SizedBox(width: 8),
          _entry(Icons.monetization_on, '费率查询', onRates),
          const SizedBox(width: 8),
          _entry(Icons.help_outline, '使用帮助', onHelp),
        ],
      ),
    );
  }

  Widget _entry(IconData icon, String label, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: AppTheme.lightGreen,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              Icon(icon, size: 20, color: AppTheme.primaryGreen),
              const SizedBox(height: 2),
              Text(label, style: const TextStyle(color: AppTheme.primaryGreen, fontWeight: FontWeight.w500, fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }
}

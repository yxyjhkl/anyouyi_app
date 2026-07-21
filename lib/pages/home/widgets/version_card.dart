import 'package:flutter/material.dart';
import '../../../models/version.dart';
import '../../../theme/app_theme.dart';

class VersionCard extends StatelessWidget {
  final InsuranceVersion version;
  final VoidCallback onTap;
  final VoidCallback? onCompare;

  const VersionCard({
    super.key,
    required this.version,
    required this.onTap,
    this.onCompare,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              colors: [
                AppTheme.primaryGreen.withValues(alpha: 0.08),
                Colors.white,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryGreen,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      version.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    version.targetAudience,
                    style: const TextStyle(color: AppTheme.greyText, fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _tag(version.scenarios),
                  const SizedBox(width: 8),
                  _tag('${version.benefitCount}项权益'),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                version.featuredService,
                style: const TextStyle(
                  color: AppTheme.darkText,
                  fontSize: 13,
                  height: 1.4,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (onCompare != null)
                    TextButton.icon(
                      onPressed: onCompare,
                      icon: const Icon(Icons.compare_arrows, size: 18),
                      label: const Text('对比'),
                      style: TextButton.styleFrom(foregroundColor: AppTheme.primaryGreen),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppTheme.lightGreen,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(text, style: const TextStyle(fontSize: 12, color: AppTheme.primaryGreen)),
    );
  }
}

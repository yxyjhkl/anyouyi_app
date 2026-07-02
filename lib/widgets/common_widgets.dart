import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SectionHeader extends StatelessWidget {
  final String title;
  final Color? color;
  final double fontSize;
  const SectionHeader({super.key, required this.title, this.color, this.fontSize = 14});

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppTheme.primaryGreen;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      color: c.withValues(alpha: 0.15),
      child: Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: c, fontSize: fontSize)),
    );
  }
}

class InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final double labelWidth;
  final double fontSize;
  final Color? labelColor;
  final Color? valueColor;

  const InfoRow({
    super.key,
    required this.label,
    required this.value,
    this.labelWidth = 80,
    this.fontSize = 13,
    this.labelColor,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: labelWidth,
            child: Text(label, style: TextStyle(fontSize: fontSize, color: labelColor ?? AppTheme.greyText)),
          ),
          Expanded(
            child: Text(value, style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w500, color: valueColor ?? AppTheme.darkText)),
          ),
        ],
      ),
    );
  }
}

class TagChip extends StatelessWidget {
  final String text;
  final Color? color;
  final double fontSize;
  final EdgeInsets padding;

  const TagChip({
    super.key,
    required this.text,
    this.color,
    this.fontSize = 12,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppTheme.primaryGreen;
    return Container(
      padding: padding,
      decoration: BoxDecoration(color: c.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)),
      child: Text(text, style: TextStyle(fontSize: fontSize, color: c, fontWeight: FontWeight.w500)),
    );
  }
}

class AccentCard extends StatelessWidget {
  final Widget child;
  final Color? accentColor;
  final EdgeInsets margin;
  final EdgeInsets padding;

  const AccentCard({
    super.key,
    required this.child,
    this.accentColor,
    this.margin = const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    final c = accentColor ?? AppTheme.primaryGreen;
    return Card(
      margin: margin,
      child: Container(
        decoration: BoxDecoration(border: Border(left: BorderSide(color: c, width: 3))),
        padding: padding,
        child: child,
      ),
    );
  }
}

class SummaryCard extends StatelessWidget {
  final String text;
  final EdgeInsets margin;

  const SummaryCard({super.key, required this.text, this.margin = const EdgeInsets.only(bottom: 8)});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: margin,
      child: Container(padding: const EdgeInsets.all(14), child: Text(text, style: const TextStyle(fontSize: 13, color: AppTheme.darkText, height: 1.6))),
    );
  }
}

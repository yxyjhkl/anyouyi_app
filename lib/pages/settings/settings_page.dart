import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/theme_provider.dart';
import '../../theme/app_theme.dart';

// TODO: 迁移到 RadioGroup / Radio 新 API，当前保留 RadioListTile 以保证交互一致。
// ignore_for_file: deprecated_member_use

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<ThemeProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _section('主题模式'),
          _modeSelector(tp, context),
          const SizedBox(height: 20),
          _section('主题色'),
          _colorSelector(tp, context),
          const SizedBox(height: 20),
          _section('字体大小'),
          _fontSelector(tp, context),
          const SizedBox(height: 20),
          _section('预览'),
          _preview(context, tp),
        ],
      ),
    );
  }

  Widget _section(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
    );
  }

  Widget _modeSelector(ThemeProvider tp, BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Column(
          children: [
            RadioListTile<ThemeModeOption>(
              title: const Text('跟随系统'),
              subtitle: const Text('自动切换日间/夜间模式'),
              value: ThemeModeOption.system,
              groupValue: tp.mode,
              activeColor: tp.primaryColor,
              onChanged: (v) { tp.setMode(v!); _showToast(context, '已切换为${v == ThemeModeOption.system ? '跟随系统' : v == ThemeModeOption.light ? '浅色模式' : '深色模式'}'); },
            ),
            RadioListTile<ThemeModeOption>(
              title: const Text('浅色模式'),
              subtitle: const Text('始终使用浅色主题'),
              value: ThemeModeOption.light,
              groupValue: tp.mode,
              activeColor: tp.primaryColor,
              onChanged: (v) { tp.setMode(v!); _showToast(context, '已切换为浅色模式'); },
            ),
            RadioListTile<ThemeModeOption>(
              title: const Text('深色模式'),
              subtitle: const Text('始终使用深色主题'),
              value: ThemeModeOption.dark,
              groupValue: tp.mode,
              activeColor: tp.primaryColor,
              onChanged: (v) { tp.setMode(v!); _showToast(context, '已切换为深色模式'); },
            ),
          ],
        ),
      ),
    );
  }

  Widget _colorSelector(ThemeProvider tp, BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _colorDot(tp, ThemeColorOption.green, '经典绿', context),
            _colorDot(tp, ThemeColorOption.orange, '平安橙', context),
            _colorDot(tp, ThemeColorOption.blue, '深邃蓝', context),
          ],
        ),
      ),
    );
  }

  Widget _colorDot(ThemeProvider tp, ThemeColorOption option, String label, BuildContext context) {
    final color = AppTheme.colorMap[option == ThemeColorOption.green ? 'green' : option == ThemeColorOption.orange ? 'orange' : 'blue']!;
    final selected = tp.color == option;
    return GestureDetector(
      onTap: () { tp.setColor(option); _showToast(context, '主题色已切换'); },
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: selected ? Border.all(color: Colors.white, width: 3) : null,
              boxShadow: selected ? [BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 8)] : null,
            ),
            child: selected ? const Icon(Icons.check, color: Colors.white, size: 20) : null,
          ),
          const SizedBox(height: 6),
          Text(label, style: TextStyle(fontSize: 11, color: selected ? color : Colors.grey, fontWeight: selected ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }

  Widget _fontSelector(ThemeProvider tp, BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('标准'),
                Text('当前：${_fontLabel(tp.fontScale)}', style: TextStyle(fontSize: 13, color: tp.primaryColor)),
                const Text('超大'),
              ],
            ),
            Slider(
              value: tp.fontScale,
              min: 0.8,
              max: 1.6,
              divisions: 4,
              activeColor: tp.primaryColor,
              label: _fontLabel(tp.fontScale),
              onChanged: (v) => tp.setFontScale(v),
              onChangeEnd: (v) => _showToast(context, '字体大小已更新'),
            ),
          ],
        ),
      ),
    );
  }

  String _fontLabel(double scale) {
    if (scale <= 0.8) return '小';
    if (scale <= 1.0) return '中';
    if (scale <= 1.2) return '大';
    return '超大';
  }

  Widget _preview(BuildContext context, ThemeProvider tp) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('标题文字预览', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: tp.primaryColor, fontWeight: FontWeight.bold) ?? TextStyle(fontSize: 18, color: tp.primaryColor)),
            const SizedBox(height: 8),
            const Text('正文文字预览 - 这里展示的是日常使用的正文字体大小效果。'),
            const SizedBox(height: 8),
            Text('辅助文字预览', style: TextStyle(fontSize: 12, color: Colors.grey[500])),
            const SizedBox(height: 12),
            Row(children: [
              Chip(label: const Text('标签'), backgroundColor: tp.primaryColor.withValues(alpha: 0.1)),
              const SizedBox(width: 8),
              ElevatedButton(onPressed: () {}, style: ElevatedButton.styleFrom(backgroundColor: tp.primaryColor), child: const Text('按钮', style: TextStyle(color: Colors.white))),
            ]),
          ],
        ),
      ),
    );
  }

  static void _showToast(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 1),
      width: 200,
    ));
  }
}

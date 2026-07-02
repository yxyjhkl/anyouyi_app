import 'package:flutter/material.dart';
import '../pages/pdf/pdf_viewer_page.dart';
import '../pages/search/global_search_page.dart';
import '../pages/help/help_page.dart';
import '../pages/competitor/competitor_page.dart';
import '../pages/proposal/proposal_page.dart';
import '../pages/settings/settings_page.dart';

class AppDrawer extends StatelessWidget {
  final int currentTab;
  final ValueChanged<int> onTabChanged;

  const AppDrawer({
    super.key,
    this.currentTab = 0,
    required this.onTabChanged,
  });

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: primaryColor),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Icon(Icons.local_hospital, color: Colors.white, size: 40),
                const SizedBox(height: 8),
                const Text('安有医权益', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('平安E生保·百万医疗', style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 13)),
              ],
            ),
          ),
          _item(context, Icons.home, '首页', currentTab == 2, () { onTabChanged(2); Navigator.pop(context); }),
          _item(context, Icons.chat, '问答', currentTab == 0, () { onTabChanged(0); Navigator.pop(context); }),
          _item(context, Icons.compare_arrows, '对比', currentTab == 1, () { onTabChanged(1); Navigator.pop(context); }),
          _item(context, Icons.assistant, '销售助手', currentTab == 3, () { onTabChanged(3); Navigator.pop(context); }),
          _item(context, Icons.recommend, '推荐 & 费率', currentTab == 4, () { onTabChanged(4); Navigator.pop(context); }),
          const Divider(),
          _item(context, Icons.description, '产品建议书', false, () {
            Navigator.pop(context);
            Navigator.push(context, MaterialPageRoute(builder: (_) => const ProposalPage()));
          }),
          _item(context, Icons.compare, '竞品对比', false, () {
            Navigator.pop(context);
            Navigator.push(context, MaterialPageRoute(builder: (_) => const CompetitorPage()));
          }),
          _item(context, Icons.picture_as_pdf, '条款原文', false, () {
            Navigator.pop(context);
            Navigator.push(context, MaterialPageRoute(builder: (_) => const PdfViewerPage()));
          }),
          _item(context, Icons.search, '全局搜索', false, () {
            Navigator.pop(context);
            Navigator.push(context, MaterialPageRoute(builder: (_) => const GlobalSearchPage()));
          }),
          _item(context, Icons.settings, '设置', false, () {
            Navigator.pop(context);
            Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsPage()));
          }),
          _item(context, Icons.help_outline, '使用帮助', false, () {
            Navigator.pop(context);
            Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpPage()));
          }),
        ],
      ),
    );
  }

  Widget _item(BuildContext context, IconData icon, String text, bool active, VoidCallback onTap) {
    final primaryColor = Theme.of(context).primaryColor;
    return Container(
      color: active ? primaryColor.withValues(alpha: 0.1) : null,
      child: ListTile(
        leading: Icon(icon, color: active ? primaryColor : Colors.grey[600]),
        title: Text(text, style: TextStyle(fontSize: 15, color: active ? primaryColor : Colors.black87)),
        trailing: active ? Icon(Icons.chevron_right, size: 16, color: primaryColor) : null,
        onTap: onTap,
      ),
    );
  }
}

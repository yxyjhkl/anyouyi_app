import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/data_repository.dart';
import '../../data/favorites_repository.dart';
import '../../theme/app_theme.dart';
import 'questionnaire_page.dart';
import '../query/rate_browser_page.dart';
import '../pdf/pdf_viewer_page.dart';

class RecommendPage extends StatelessWidget {
  const RecommendPage({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<DataRepository>();
    final favs = context.watch<FavoritesRepository>();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.menu), onPressed: () => Scaffold.of(context).openDrawer()),
        title: const Text('推荐 & 费率')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _card(
            icon: Icons.auto_awesome,
            title: '智能推荐',
            subtitle: '回答几个问题，找到最适合您的版本',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const QuestionnairePage())),
          ),
          const SizedBox(height: 12),
          _card(
            icon: Icons.monetization_on,
            title: '费率查询',
            subtitle: '查看各版本保费',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RateBrowserPage())),
          ),
          const SizedBox(height: 12),
          _card(
            icon: Icons.picture_as_pdf,
            title: '条款原文',
            subtitle: '产品条款PDF原文（${repo.versions.length}个版本）',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PdfViewerPage())),
          ),
          const SizedBox(height: 20),
          Row(children: [
            const Icon(Icons.star, size: 16, color: Colors.amber),
            const SizedBox(width: 6),
            Text('热门产品 (${repo.versions.length}版)', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.darkText)),
          ]),
          const SizedBox(height: 8),
          ...repo.versions.map((v) => Card(
            margin: const EdgeInsets.only(bottom: 6),
            child: ListTile(
              dense: true,
              leading: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: AppTheme.primaryGreen, borderRadius: BorderRadius.circular(4)),
                child: Text(v.name, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
              ),
              title: Text(v.insuranceProduct, style: const TextStyle(fontSize: 13)),
              subtitle: Text(v.scenarios, style: const TextStyle(fontSize: 11), maxLines: 1),
              trailing: IconButton(
                icon: Icon(
                  favs.isFavorite('版本', v.id.toString()) ? Icons.star : Icons.star_border,
                  color: favs.isFavorite('版本', v.id.toString()) ? Colors.amber : AppTheme.greyText,
                  size: 20,
                ),
                onPressed: () => favs.toggle(FavoriteItem(type: '版本', id: v.id.toString(), title: v.name, subtitle: v.insuranceProduct)),
              ),
            ),
          )),
        ],
      ),
    );
  }

  Widget _card({required IconData icon, required String title, required String subtitle, required VoidCallback onTap}) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppTheme.lightGreen,
          child: Icon(icon, color: AppTheme.primaryGreen),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

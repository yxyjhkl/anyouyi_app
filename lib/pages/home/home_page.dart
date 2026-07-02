import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/data_repository.dart';
import '../../data/favorites_repository.dart';
import 'widgets/version_card.dart';
import 'widgets/quick_entries.dart';
import 'version_detail_page.dart';
import '../upgrade_paths/upgrade_paths_page.dart';
import '../notes/notes_page.dart';
import '../query/rate_browser_page.dart';
import '../help/help_page.dart';
import '../search/global_search_page.dart';
import '../pdf/pdf_viewer_page.dart';
import '../../theme/app_theme.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<DataRepository>();
    final versions = repo.versions;
    final favs = context.watch<FavoritesRepository>();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.menu), onPressed: () => Scaffold.of(context).openDrawer()),
        title: const Text('安有医权益'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GlobalSearchPage())),
          ),
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PdfViewerPage())),
          ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotesPage())),
          ),
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpPage())),
          ),
        ],
      ),
      body: versions.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () async {
                await repo.load();
              },
              child: ListView(
                key: const PageStorageKey('home_list'),
                children: [
                  QuickEntries(
                    onUpgradePaths: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const UpgradePathsPage())),
                    onNotes: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotesPage())),
                    onRates: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RateBrowserPage())),
                    onHelp: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpPage())),
                  ),
                  if (favs.items.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                      child: Row(children: [
                        const Icon(Icons.star, size: 16, color: Colors.amber),
                        const SizedBox(width: 6),
                        const Text('我的收藏', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.darkText)),
                        const Spacer(),
                        GestureDetector(
                          onTap: () => {},
                          child: Text('${favs.items.length}项', style: const TextStyle(fontSize: 12, color: AppTheme.greyText)),
                        ),
                      ]),
                    ),
                    SizedBox(
                      height: 80,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: favs.items.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (_, i) {
                          final f = favs.items[i];
                          return GestureDetector(
                            onTap: () {
                              if (f.type == '版本') {
                                final v = repo.getVersionById(int.tryParse(f.id) ?? -1);
                                if (v != null) {
                                  Navigator.push(context, MaterialPageRoute(builder: (_) => VersionDetailPage(version: v)));
                                }
                              }
                            },
                            child: Container(
                              width: 140,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.amber.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.amber.withValues(alpha: 0.2)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(children: [
                                    const Icon(Icons.star, size: 12, color: Colors.amber),
                                    const SizedBox(width: 4),
                                    Expanded(child: Text(f.type, style: const TextStyle(fontSize: 10, color: AppTheme.greyText), overflow: TextOverflow.ellipsis)),
                                  ]),
                                  const SizedBox(height: 4),
                                  Text(f.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500), maxLines: 2, overflow: TextOverflow.ellipsis),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ] else ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey[200]!),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.star_border, size: 22, color: AppTheme.greyText),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('暂无收藏', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppTheme.darkText)),
                                  const SizedBox(height: 2),
                                  Text('浏览产品详情时点击星标即可收藏', style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    child: Row(children: [
                      const Icon(Icons.list, size: 16, color: AppTheme.primaryGreen),
                      const SizedBox(width: 6),
                      const Text('产品列表', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.darkText)),
                      Text('（共${versions.length}个版本）', style: const TextStyle(fontSize: 12, color: AppTheme.greyText)),
                    ]),
                  ),
                  ...versions.map((v) => VersionCard(
                    version: v,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => VersionDetailPage(version: v))),
                  )),
                  const SizedBox(height: 24),
                ],
              ),
            ),
    );
  }
}

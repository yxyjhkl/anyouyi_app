import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/data_repository.dart';
import '../../models/note_category.dart';
import '../../theme/app_theme.dart';

class NotesPage extends StatelessWidget {
  const NotesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<DataRepository>();

    return Scaffold(
      appBar: AppBar(title: const Text('注意事项')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: repo.notes.map((cat) => _categoryCard(cat)).toList(),
      ),
    );
  }

  Widget _categoryCard(NoteCategory cat) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 6)],
      ),
      child: ExpansionTile(
        title: Text(cat.category, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.primaryGreen)),
        children: cat.items.map((item) {
          return Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: Colors.grey.withValues(alpha: 0.08))),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 4),
                Text(
                  item.content,
                  style: const TextStyle(fontSize: 12, color: AppTheme.darkText, height: 1.5),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

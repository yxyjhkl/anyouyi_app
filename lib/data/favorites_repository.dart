import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoriteItem {
  final String type;
  final String id;
  final String title;
  final String subtitle;

  FavoriteItem({
    required this.type,
    required this.id,
    required this.title,
    this.subtitle = '',
  });

  Map<String, dynamic> toJson() => {'type': type, 'id': id, 'title': title, 'subtitle': subtitle};

  factory FavoriteItem.fromJson(Map<String, dynamic> json) => FavoriteItem(
    type: json['type'] as String,
    id: json['id'] as String,
    title: json['title'] as String,
    subtitle: (json['subtitle'] as String?) ?? '',
  );
}

class FavoritesRepository extends ChangeNotifier {
  List<FavoriteItem> _items = [];
  static const _key = 'favorites';

  List<FavoriteItem> get items => List.unmodifiable(_items);

  bool isFavorite(String type, String id) {
    return _items.any((f) => f.type == type && f.id == id);
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_key);
    if (json != null) {
      final list = jsonDecode(json) as List;
      _items = list.map((e) => FavoriteItem.fromJson(e)).toList();
    }
    notifyListeners();
  }

  Future<void> toggle(FavoriteItem item) async {
    final existing = _items.indexWhere((f) => f.type == item.type && f.id == item.id);
    if (existing >= 0) {
      _items.removeAt(existing);
    } else {
      _items.add(item);
    }
    await _save();
    notifyListeners();
  }

  Future<void> remove(String type, String id) async {
    _items.removeWhere((f) => f.type == type && f.id == id);
    await _save();
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final json = jsonEncode(_items.map((f) => f.toJson()).toList());
    await prefs.setString(_key, json);
  }

  @override
  void dispose() {
    // 当前为应用级单例，保留 dispose 以符合 ChangeNotifier 规范。
    super.dispose();
  }
}

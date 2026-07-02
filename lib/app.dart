import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme/theme_provider.dart';
import 'widgets/app_drawer.dart';
import 'pages/home/home_page.dart';
import 'pages/compare/compare_page.dart';
import 'pages/query/query_page.dart';
import 'pages/recommend/recommend_page.dart';
import 'pages/sales_assistant/sales_assistant_page.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  int _currentIndex = 2;

  final _pages = const [
    QueryPage(),
    CompareSelectPage(),
    HomePage(),
    SalesAssistantPage(),
    RecommendPage(),
  ];

  Brightness _resolveBrightness(Brightness platformBrightness, ThemeProvider tp) {
    switch (tp.mode) {
      case ThemeModeOption.system: return platformBrightness;
      case ThemeModeOption.light: return Brightness.light;
      case ThemeModeOption.dark: return Brightness.dark;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<ThemeProvider>();
    Brightness brightness;
    try {
      brightness = PlatformDispatcher.instance.platformBrightness;
    } catch (_) {
      brightness = Brightness.light;
    }
    final resolved = _resolveBrightness(brightness, tp);
    final theme = tp.buildTheme(resolved);

    return MaterialApp(
      title: '安有医权益',
      debugShowCheckedModeBanner: false,
      theme: theme,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(tp.fontScale)),
          child: child!,
        );
      },
      home: Scaffold(
        drawer: AppDrawer(
          currentTab: _currentIndex,
          onTabChanged: (i) {
            setState(() => _currentIndex = i);
            // 不在此处 pop 抽屉：AppDrawer._item 已调用 Navigator.pop，
            // 否则会双重 pop，第二次 pop 会把 home 路由弹出导致黑屏。
          },
        ),
        body: IndexedStack(
          index: _currentIndex,
          children: _pages,
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          type: BottomNavigationBarType.fixed,
          selectedItemColor: tp.primaryColor,
          unselectedItemColor: Colors.grey,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.chat), label: '问答'),
            BottomNavigationBarItem(icon: Icon(Icons.compare_arrows), label: '对比'),
            BottomNavigationBarItem(icon: Icon(Icons.home), label: '首页'),
            BottomNavigationBarItem(icon: Icon(Icons.assistant), label: '销售'),
            BottomNavigationBarItem(icon: Icon(Icons.recommend), label: '推荐'),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../theme/app_theme.dart';

class OnboardingPage extends StatefulWidget {
  static const _shownKey = 'onboarding_shown';

  static Future<bool> hasShown() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_shownKey) ?? false;
  }

  static Future<void> markShown() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_shownKey, true);
  }

  final VoidCallback onDone;

  const OnboardingPage({super.key, required this.onDone});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  int _page = 0;
  final _controller = PageController();

  static const _pages = [
    _OnboardPage(
      icon: Icons.search,
      title: '权益查询',
      description: '快速查询安有医E生保全系列产品的保障内容、费率计划和版本对比',
      color: Colors.blue,
      extraHint: '支持搜索知识库、销售话术和异议处理',
    ),
    _OnboardPage(
      icon: Icons.compare_arrows,
      title: '版本对比',
      description: '最多5个版本并排对比，核心参数、保险责任、增值服务一目了然',
      color: Colors.orange,
      extraHint: '横滑查看更多列，支持截图分享给客户',
    ),
    _OnboardPage(
      icon: Icons.description_outlined,
      title: '产品建议书',
      description: '填写客户信息，一键生成精美保费建议书，包含保费计算和保障详情',
      color: AppTheme.primaryGreen,
      extraHint: '支持保存到相册、复制文字或直接分享',
    ),
    _OnboardPage(
      icon: Icons.assistant,
      title: '销售助手',
      description: '场景化话术、异议处理模板，帮助您更专业地回应客户疑问',
      color: Colors.purple,
      extraHint: '涵盖首次接触、异议回应、促成签约全流程',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (i) => setState(() => _page = i),
                children: _pages.map((p) => p).toList(),
              ),
            ),
            _buildIndicator(),
            _buildButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(_pages.length, (i) => AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: _page == i ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: _page == i ? AppTheme.primaryGreen : Colors.grey[300],
            borderRadius: BorderRadius.circular(4),
          ),
        )),
      ),
    );
  }

  Widget _buildButton() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 0, 32, 32),
      child: SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton(
          onPressed: () {
            if (_page < _pages.length - 1) {
              _controller.animateToPage(_page + 1, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
            } else {
              OnboardingPage.markShown();
              widget.onDone();
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryGreen,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: Text(
            _page < _pages.length - 1 ? '下一步' : '开始使用',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}

class _OnboardPage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color color;
  final String extraHint;

  const _OnboardPage({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
    required this.extraHint,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 48, color: color),
          ),
          const SizedBox(height: 32),
          Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.darkText)),
          const SizedBox(height: 12),
          Text(description, style: TextStyle(fontSize: 15, color: Colors.grey[600], height: 1.5), textAlign: TextAlign.center),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: AppTheme.lightGreen,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lightbulb_outline, size: 16, color: AppTheme.primaryGreen),
                const SizedBox(width: 8),
                Flexible(child: Text(extraHint, style: TextStyle(fontSize: 12, color: Colors.grey[600]))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

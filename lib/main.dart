import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'data/data_repository.dart';
import 'data/favorites_repository.dart';
import 'theme/theme_provider.dart';
import 'pages/onboarding/onboarding_page.dart';
import 'app.dart';

/// 全局错误处理：把 Flutter 框架捕获的 build/layout 异常打印到 stderr，
/// 便于 release 模式下通过 `adb logcat` 抓取定位，而不是被默认 ErrorWidget
/// 渲染成无任何信息的纯灰屏。
void _registerFlutterErrorHandlers() {
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    debugPrint('[FlutterError] ${details.exception}\n${details.stack}');
  };
  // 捕获那些 FlutterError 抓不到的异步/zone 外异常。
  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    debugPrint('[PlatformError] $error\n$stack');
    return true;
  };
  // 全局兜底：任何子树 build 抛出的异常，默认会被 release 模式的
  // ErrorWidget 渲染成无任何信息的纯灰/黑屏，这里替换成可读的错误页。
  // 在 main() 中一次性设置，确保在任何 widget build 之前就已生效。
  // 注意：release 下也直接显示异常文本，便于无 adb 时直接在屏幕上定位根因。
  ErrorWidget.builder = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    final exception = details.exception;
    debugPrint('[ErrorWidget] $exception\n${details.stack}');
    return Material(
      color: const Color(0xFFF5F5F5),
      child: SingleChildScrollView(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
                const SizedBox(height: 12),
                const Text('页面出现异常', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: const Color(0xFFFFEBEE), borderRadius: BorderRadius.circular(8)),
                  child: Text(
                    '$exception',
                    style: const TextStyle(fontSize: 12, color: Colors.red, height: 1.4),
                    textAlign: TextAlign.left,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  '请返回重试，若反复出现请联系开发者',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  };
}

void main() {
  _registerFlutterErrorHandlers();

  // 立即挂载一个轻量启动壳，让 Flutter 引擎尽快绘制首帧，
  // 避免在数据加载完成前屏幕一直停留在原生启动屏（中低端机首启易被误判为卡死/灰屏）。
  runApp(const _BootstrapApp());

  // 在 guarded zone 内执行真正的启动逻辑；zone 内未捕获的异常会进入 onError。
  runZonedGuarded(() {
    // _BootstrapApp 内部的 FutureBuilder 会驱动数据加载并切换到正式 App。
  }, (Object error, StackTrace stack) {
    debugPrint('[ZoneError] $error\n$stack');
  });
}

/// 启动壳：显示加载状态，异步完成数据加载后再切换到正式 App。
class _BootstrapApp extends StatelessWidget {
  const _BootstrapApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: _BootstrapLoader(),
    );
  }
}

class _BootstrapLoader extends StatefulWidget {
  @override
  State<_BootstrapLoader> createState() => _BootstrapLoaderState();
}

class _BootstrapLoaderState extends State<_BootstrapLoader> {
  final DataRepository _repo = DataRepository();
  final FavoritesRepository _favRepo = FavoritesRepository();
  final ThemeProvider _themeP = ThemeProvider();
  late Future<_BootstrapResult> _future;

  Future<_BootstrapResult> _load() async {
    final loadResult = await _repo.load();
    await _favRepo.load();
    await _themeP.load();
    final onboardingShown = await OnboardingPage.hasShown();
    return _BootstrapResult(
      repo: _repo,
      favRepo: _favRepo,
      themeP: _themeP,
      onboardingShown: onboardingShown,
      loadResult: loadResult,
    );
  }

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_BootstrapResult>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          final err = snapshot.error;
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 56, color: Colors.orange),
                    const SizedBox(height: 16),
                    const Text('应用数据加载失败', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(
                      err != null ? '${err.runtimeType}: $err' : '未知错误',
                      style: const TextStyle(fontSize: 13, color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () => setState(() => _future = _load()),
                      child: const Text('重试'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final r = snapshot.data!;
        if (!r.loadResult.success) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.warning_amber_rounded, size: 56, color: Colors.orange),
                    const SizedBox(height: 16),
                    const Text('部分数据加载失败', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(
                      '以下资源未能加载，可能影响部分功能：\n${r.loadResult.errors.join('\n')}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () => setState(() => _future = _load()),
                      child: const Text('重试'),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(builder: (_) => _AppEntry(onboardingShown: r.onboardingShown)),
                        );
                      },
                      child: const Text('继续使用'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: r.repo),
            ChangeNotifierProvider.value(value: r.favRepo),
            ChangeNotifierProvider.value(value: r.themeP),
          ],
          child: _AppEntry(onboardingShown: r.onboardingShown),
        );
      },
    );
  }
}

class _BootstrapResult {
  final DataRepository repo;
  final FavoritesRepository favRepo;
  final ThemeProvider themeP;
  final bool onboardingShown;
  final LoadResult loadResult;

  const _BootstrapResult({
    required this.repo,
    required this.favRepo,
    required this.themeP,
    required this.onboardingShown,
    required this.loadResult,
  });
}

class _AppEntry extends StatefulWidget {
  final bool onboardingShown;
  const _AppEntry({required this.onboardingShown});

  @override
  State<_AppEntry> createState() => _AppEntryState();
}

class _AppEntryState extends State<_AppEntry> {
  late bool _showOnboarding;

  @override
  void initState() {
    super.initState();
    _showOnboarding = !widget.onboardingShown;
  }

  @override
  Widget build(BuildContext context) {
    if (_showOnboarding) {
      return OnboardingPage(onDone: () => setState(() => _showOnboarding = false));
    }
    return const App();
  }
}

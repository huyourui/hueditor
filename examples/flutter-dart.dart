import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

/**
 * HuEditor Flutter WebView 调用示例
 * 依赖：webview_flutter 插件
 * 功能：加载 HuEditor.html，通过 JavaScript Channel 与编辑器交互。
 */
void main() => runApp(const HuEditorApp());

class HuEditorApp extends StatelessWidget {
  const HuEditorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HuEditor Flutter 示例',
      home: const EditorPage(),
    );
  }
}

class EditorPage extends StatefulWidget {
  const EditorPage({super.key});

  @override
  State<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends State<EditorPage> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel(
        'flutterBridge',
        onMessageReceived: (JavaScriptMessage message) {
          // 接收前端主动发送的消息
          debugPrint('来自 HuEditor：${message.message}');
        },
      )
      ..setNavigationDelegate(NavigationDelegate(
        onPageFinished: (String url) {
          // 页面加载完成后配置上传接口
          _setUploadConfig('https://your-domain.com/upload.php', 'your-secret-token');
        },
      ))
      // 加载本地 asset：需在 pubspec.yaml 中声明 HuEditor.html
      ..loadFlutterAsset('assets/HuEditor.html');
  }

  // 调用编辑器 JS 方法
  Future<void> _runJS(String script) async {
    await _controller.runJavaScript(script);
  }

  Future<void> _setContent(String markdown) async {
    final json = _escapeJson(markdown);
    await _runJS('GlobalMD.setContent($json);');
  }

  Future<String> _getContent() async {
    final result = await _controller.runJavaScriptReturningResult('GlobalMD.getContent();');
    return result.toString();
  }

  Future<void> _clear() async => _runJS('GlobalMD.clear();');

  Future<void> _setUploadConfig(String apiUrl, String authToken) async {
    await _runJS("GlobalMD.setUploadConfig('\${_escapeJs(apiUrl)}', '\${_escapeJs(authToken)}');");
  }

  String _escapeJson(String s) {
    // 简单 JSON 字符串转义
    return '"${s.replaceAll('\\', '\\\\').replaceAll('"', '\\"').replaceAll('\n', '\\n').replaceAll('\r', '\\r').replaceAll('\t', '\\t')}"';
  }

  String _escapeJs(String s) {
    return s.replaceAll('\\', '\\\\').replaceAll("'", "\\'");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('HuEditor Flutter 示例')),
      body: Column(
        children: [
          Expanded(child: WebViewWidget(controller: _controller)),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () => _setContent('# Flutter 示例\n\n从 Flutter 写入 **Markdown**。'),
                  child: const Text('写入'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final content = await _getContent();
                    if (context.mounted) {
                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(content: Text(content)),
                      );
                    }
                  },
                  child: const Text('读取'),
                ),
                ElevatedButton(
                  onPressed: _clear,
                  child: const Text('清空'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

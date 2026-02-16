import 'dart:convert'; // for HtmlEscape
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Safe WebView Demo',
      home: const SafeWebViewPage(),
    );
  }
}

class SafeWebViewPage extends StatefulWidget {
  const SafeWebViewPage({super.key});
  @override
  State<SafeWebViewPage> createState() => _SafeWebViewPageState();
}

class _SafeWebViewPageState extends State<SafeWebViewPage> {
  final TextEditingController _controller = TextEditingController();
  late final WebViewController _webViewController;
  String _status = 'Enter text and press Show';

  @override
  void initState() {
    super.initState();
    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted) // JS allowed but input is escaped
      ..loadHtmlString('<html><body><p>Ready</p></body></html>');
  }

  // HTML-escape the user input to neutralize special chars
  String escapeForHtml(String input) {
    return const HtmlEscape(HtmlEscapeMode.element).convert(input);
  }

  void _showInWebView() {
    final raw = _controller.text;
    final safe = escapeForHtml(raw);
    // compose a simple HTML that displays escaped text inside a <pre> block
    final html = '''
    <!doctype html>
    <html>
      <head><meta name="viewport" content="width=device-width, initial-scale=1.0"></head>
      <body>
        <h3>Safe Preview</h3>
        <pre style="white-space:pre-wrap; font-family:monospace;">$safe</pre>
      </body>
    </html>
    ''';
    _webViewController.loadHtmlString(html);
    setState(() => _status = 'Rendered safely (input escaped)');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Escape Example — WebView')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'User input (try <script>alert(1)</script>)',
                border: OutlineInputBorder(),
              ),
              minLines: 1,
              maxLines: 3,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(onPressed: _showInWebView, child: const Text('Show in WebView')),
              const SizedBox(width: 12),
              Text(_status),
            ],
          ),
          const Divider(),
          Expanded(
            child: WebViewWidget(controller: _webViewController),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

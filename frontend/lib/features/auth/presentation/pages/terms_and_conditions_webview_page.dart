import 'package:flutter/material.dart';
import 'package:super_app/core/localization/generated/strings.g.dart';
import 'package:webview_flutter/webview_flutter.dart';

class TermsAndConditionsWebviewPage extends StatefulWidget {
  final String url;

  const TermsAndConditionsWebviewPage({super.key, required this.url});

  @override
  State<TermsAndConditionsWebviewPage> createState() => _TermsAndConditionsWebviewPageState();
}

class _TermsAndConditionsWebviewPageState extends State<TermsAndConditionsWebviewPage> {
  late final WebViewController _controller;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            // Update loading bar.
          },
          onPageStarted: (String url) {
            setState(() {
              _isLoading = true;
            });
          },
          onPageFinished: (String url) {
            setState(() {
              _isLoading = false;
            });
          },
          onWebResourceError: (WebResourceError error) {
            debugPrint('Page resource error: ${error.description}');
            // Optionally show an error message to the user
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(t.strings.auth.register.title)),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading) const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}

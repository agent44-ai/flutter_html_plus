import 'package:flutter/material.dart';
import 'package:flutter_html_plus/flutter_html_plus.dart';
import 'package:webview_flutter/webview_flutter.dart';

class IframeWidget extends StatelessWidget {
  const IframeWidget({
    super.key,
    required ExtensionContext? extensionContext,
    NavigationDelegate? navigationDelegate,
  });

  @override
  Widget build(BuildContext context) {
    return const Text(
        "Iframes are currently not supported in this environment");
  }
}

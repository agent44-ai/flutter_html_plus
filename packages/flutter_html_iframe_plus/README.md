# flutter_html_iframe_plus

Iframe widget for flutter_html_plus.

This package renders iframes using the [`webview_flutter`](https://pub.dev/packages/webview_flutter) plugin. 

When rendering iframes, the package considers the width, height, and sandbox attributes. 

Sandbox controls the JavaScript mode of the webview - a value of `null` or `allow-scripts` will set `javascriptMode: JavascriptMode.unrestricted`, otherwise it will set `javascriptMode: JavascriptMode.disabled`.

#### Registering the `IframeHtmlExtension`:

```dart
Widget html = Html(
  extensions: {
    IframeHtmlExtension(),
  }
);
```
You can set the `navigationDelegate` of the webview with the `navigationDelegate` property on `IframeHtmlExtension`. This allows you to block or allow the loading of certain URLs.

#### `NavigationDelegate` example:

```dart
Widget html = Html(
  extensions: {
    IframeHtmlExtension(navigationDelegate: (NavigationRequest request) {
      if (request.url.contains("google.com/images")) {
        return NavigationDecision.prevent;
      } else {
        return NavigationDecision.navigate;
      }
    }),
  }
);
```

## Maintained by agent44

<a href="https://agent44.ai"><img src="https://raw.githubusercontent.com/agent44-ai/flutter_html_plus/main/doc/maintained-by-agent44.png" alt="Maintained by agent44. Proudly maintained by the team at agent44, AI agents that handle support inside your app."></a>

Proudly maintained by the team at [agent44](https://agent44.ai), AI agents that handle support inside your app.

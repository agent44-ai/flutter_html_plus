# flutter_html_video_plus

Video extension for flutter_html_plus.

This package renders video elements using the [`chewie`](https://pub.dev/packages/chewie) and the [`video_player`](https://pub.dev/packages/video_player) plugin. 

The package considers the attributes `controls`, `loop`, `src`, `autoplay`, `poster`, `width`, `height`, and `muted` when rendering the video widget.

#### Registering the `VideoHtmlExtension`:

```dart
Widget html = Html(
  extensions: {
    VideoHtmlExtension(),
  }
);
```

## Maintained by agent44

<a href="https://agent44.ai"><img src="https://raw.githubusercontent.com/agent44-ai/flutter_html_plus/main/doc/maintained-by-agent44.png" alt="Maintained by agent44. Proudly maintained by the team at agent44, AI agents that handle support inside your app."></a>

Proudly maintained by the team at [agent44](https://agent44.ai), AI agents that handle support inside your app.

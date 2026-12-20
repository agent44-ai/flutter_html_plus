# flutter_html_audio_plus

Audio extension for flutter_html_plus.

This package renders audio elements using the [`chewie_audio`](https://pub.dev/packages/chewie_audio) and the [`video_player`](https://pub.dev/packages/video_player) plugin.

The package considers the attributes `controls`, `loop`, `src`, `autoplay`, `width`, and `muted` when rendering the audio widget.

#### Registering the `AudioHtmlExtension`:

```dart
Widget html = Html(
  extensions: {
    AudioHtmlExtension(),
  }
);
```

## Maintained by agent44

Proudly maintained by the team at [agent44](https://agent44.ai), AI agents that handle support inside your app.

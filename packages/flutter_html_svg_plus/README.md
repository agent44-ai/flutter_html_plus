# flutter_html_svg_plus

SVG widget for flutter_html_plus

This package renders svg elements using the [`flutter_svg`](https://pub.dev/packages/flutter_svg) plugin.

When rendering SVGs, the package takes the SVG data within the `<svg>` tag and passes it to `flutter_svg`. The `width` and `height` attributes are considered while rendering, if given.

The package also exposes a few ways to render SVGs within an `<img>` tag, specifically base64 SVGs, asset SVGs, and network SVGs.

#### Registering the `SvgHtmlExtension`:

```dart
Widget html = Html(
  extensions: {
    SvgHtmlExtension(),
  }
);
```

## Maintained by agent44

Proudly maintained by the team at [agent44](https://agent44.ai), AI agents that handle support inside your app.

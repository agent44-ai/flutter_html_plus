<img src="https://raw.githubusercontent.com/agent44-ai/flutter_html_plus/main/doc/banner.png" alt="Flutter HTML Plus: render HTML and CSS as Flutter widgets. Builds again, with the old bugs fixed.">

# flutter_html_plus

[![pub package](https://img.shields.io/pub/v/flutter_html_plus.svg)](https://pub.dev/packages/flutter_html_plus)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

**Render HTML and CSS as Flutter widgets.** Articles, help pages, emails, recipes, rich text from your CMS: pass in an HTML string and get native Flutter widgets back, styled with CSS.

Already using `flutter_html`? Change the package name in your imports and your app keeps working, minus the bugs. Every class (`Html`, `Style`, `TagExtension` and the rest) keeps its name.

<p align="center">
  <img src="https://raw.githubusercontent.com/agent44-ai/flutter_html_plus/main/doc/screenshots/framed/ios_help.png" width="240" alt="iOS: a help article with a pricing table, a tip box and a numbered list">
  <img src="https://raw.githubusercontent.com/agent44-ai/flutter_html_plus/main/doc/screenshots/framed/android_recipe.png" width="240" alt="Android: a recipe with nested lists and styled text">
  <img src="https://raw.githubusercontent.com/agent44-ai/flutter_html_plus/main/doc/screenshots/framed/ios_notes.png" width="240" alt="iOS dark mode: release notes with styled list items, sub and sup, and a blockquote">
</p>

## Why flutter_html_plus?

`flutter_html` stopped building when `html` 0.15.7 came out, and a long list of rendering bugs had piled up. They're fixed here:

| You saw | Now |
| --- | --- |
| `The method 'matches' isn't defined` after `html` 0.15.7 | Builds with every `html` 0.15.x |
| `:nth-child`, `:first-of-type` and friends ignored in `style` | Supported, including `An+B`, `odd`, `even` |
| `<ol start>`, `<li value>` and `<ol type>` ignored | Numbered the way a browser does |
| `list-style-type: none` ignored, a stray `0` on bare `<li>` | Fixed |
| Nested lists with doubled indents and gaps | Nested lists line up |
| A crash on `<style>` blocks with `@media` | No crash |
| "Feature tag must be exactly four characters long" | `font-feature-settings` parsed properly |
| Inherited font sizes and line heights coming out too large | Match the browser |
| `text-indent` and percentage widths ignored | Supported |
| `<hr>` hundreds of pixels tall, or ignoring `width: 20%` | Renders as expected |
| Bold or coloured text losing its style inside links | Keeps its style |
| `&nbsp;` at the start or end of a line dropped | Kept |
| A missing space after a `TagExtension` | Kept |
| `<button>`, `<label>`, `<form>` content hidden | Shown as text |
| `<ruby>` text disappearing | Text and annotations render |
| `<sub>` text clipped | Stays inside the line |
| Nested tables throwing layout errors | Render |
| Only the first `TagWrapExtension` working | Each one wraps its own tags |
| `ImageExtension` ignoring relative `src` or crashing without a builder | Works |
| `<iframe>` breaking web builds (`platformViewRegistry`) | Builds for web and WebAssembly |
| `package:flutter/material.dart` deprecation warnings on Flutter 3.47+ | Uses `widgets.dart` |

## Quick start

```sh
flutter pub add flutter_html_plus
```

```dart
import 'package:flutter_html_plus/flutter_html_plus.dart';

Html(
  data: """
    <h1>Lemon butter pasta</h1>
    <p>Ready in <b>20 minutes</b>. Serves 2.</p>
    <ol>
      <li>Boil the pasta.</li>
      <li>Melt the butter with lemon zest.</li>
      <li>Toss together and season.</li>
    </ol>
  """,
  style: {
    "h1": Style(color: const Color(0xFF1A1A1A)),
    "li:nth-child(odd)": Style(backgroundColor: const Color(0xFFFFF6D6)),
  },
  onLinkTap: (url, attributes, element) {
    // Open the link.
  },
);
```

## Migrating from flutter_html

1. In `pubspec.yaml`, replace `flutter_html` with `flutter_html_plus` (and each `flutter_html_<name>` extension with `flutter_html_<name>_plus`).
2. Replace `package:flutter_html/flutter_html.dart` with `package:flutter_html_plus/flutter_html_plus.dart` in your imports.

That's it. The API is the same as `flutter_html` 3.0.0.

## The Html widget

There are two constructors:

- `Html(data: ...)` takes an HTML string.
- `Html.fromDom(document: ...)` takes a parsed `dom.Document`, so you can clean up or change the HTML first without turning it back into a string.

| Parameter | What it does |
| --- | --- |
| `data` | The HTML to render (with `Html()`). |
| `document` | The parsed document to render (with `Html.fromDom()`). |
| `style` | A map of CSS selectors to `Style`, for example `{"p.note": Style(fontSize: FontSize(14))}`. |
| `extensions` | Custom rendering for any tag, using `TagExtension`, `ImageExtension`, `TagWrapExtension` or your own `HtmlExtension`. |
| `onLinkTap` | Called with the URL, attributes and element when a link is tapped. |
| `shrinkWrap` | Size to the content instead of filling the width. Set it when the widget sits in a `Row`. |
| `onlyRenderTheseTags` | Render only these tags. Include `html` and `body`, since your HTML is wrapped in them. |
| `doNotRenderTheseTags` | Skip these tags. |

The upstream wiki still describes the supported [HTML tags](https://github.com/Sub6Resources/flutter_html/wiki/Supported-HTML-Elements), [CSS properties](https://github.com/Sub6Resources/flutter_html/wiki/Supported-CSS-Attributes), [Style](https://github.com/Sub6Resources/flutter_html/wiki/How-To-Use-Style) and [extensions](https://github.com/Sub6Resources/flutter_html/wiki/How-To-Use-Extensions) accurately for this package.

### Rendering a custom tag

```dart
Html(
  data: "<p>Press <kbd>Ctrl</kbd> + <kbd>S</kbd> to save.</p>",
  extensions: [
    TagExtension(
      tagsToExtend: {"kbd"},
      builder: (context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFF999999)),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(context.innerHtml),
      ),
    ),
  ],
);
```

## Extension packages

Tags that need a heavier dependency live in their own packages, so you only add what you use:

| Package | Renders | Using |
| --- | --- | --- |
| `flutter_html_table_plus` | `<table>`, with `rowspan` and `colspan` | [`flutter_layout_grid`](https://pub.dev/packages/flutter_layout_grid) |
| `flutter_html_svg_plus` | `<svg>`, and SVG files in `<img>` | [`flutter_svg`](https://pub.dev/packages/flutter_svg) |
| `flutter_html_math_plus` | `<math>` (MathML) | [`flutter_math_fork`](https://pub.dev/packages/flutter_math_fork) |
| `flutter_html_iframe_plus` | `<iframe>` | [`webview_flutter`](https://pub.dev/packages/webview_flutter) |
| `flutter_html_video_plus` | `<video>` | [`chewie`](https://pub.dev/packages/chewie), [`video_player`](https://pub.dev/packages/video_player) |
| `flutter_html_audio_plus` | `<audio>` | [`chewie_audio`](https://pub.dev/packages/chewie_audio), [`video_player`](https://pub.dev/packages/video_player) |
| `flutter_html_all_plus` | All of the above | |

Add the package, then register its extension:

```dart
import 'package:flutter_html_table_plus/flutter_html_table_plus.dart';

Html(
  data: myHtml,
  extensions: [
    TableHtmlExtension(),
  ],
);
```

The extensions are `TableHtmlExtension`, `SvgHtmlExtension`, `MathHtmlExtension`, `IframeHtmlExtension`, `VideoHtmlExtension` and `AudioHtmlExtension`.

### LaTeX

To render a TeX string, put it in a custom tag such as `<tex>` and render it with `flutter_math_fork`:

```dart
Html(
  data: r"<tex>e^{i\pi} + 1 = 0</tex>",
  extensions: [
    TagExtension(
      tagsToExtend: {"tex"},
      builder: (context) => Math.tex(
        context.innerHtml,
        mathStyle: MathStyle.display,
        textStyle: context.styledElement?.style.generateTextStyle(),
        onErrorFallback: (e) => Text(e.message),
      ),
    ),
  ],
);
```

## FAQ

**My `<table>`, `<svg>`, `<video>` or other tag doesn't show up.** It needs its extension package. See [Extension packages](#extension-packages).

**How do I put `Html` in a `Row`?** Set `shrinkWrap: true` and wrap it in `Expanded`.

## Example

The [example app](example) shows most tags and CSS properties side by side. Run it with `flutter run` from the `example` folder.

## Contributing

Found a bug or want a feature? [Open an issue](https://github.com/agent44-ai/flutter_html_plus/issues). Pull requests are welcome.

## Maintained by agent44

<a href="https://agent44.ai"><img src="https://raw.githubusercontent.com/agent44-ai/flutter_html_plus/main/doc/maintained-by-agent44.png" alt="Maintained by agent44. Proudly maintained by the team at agent44, AI agents that handle support inside your app."></a>

Proudly maintained by the team at [agent44](https://agent44.ai), AI agents that handle support inside your app.

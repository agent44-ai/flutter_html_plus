## 1.0.2

 - Works with flutter_html_plus 4.0.0.
 - README: add the agent44 footer image.

## 1.0.1

 - First release as `flutter_html_iframe_plus`, part of [flutter_html_plus](https://pub.dev/packages/flutter_html_plus). Same API as `flutter_html_iframe` 3.0.0.
 - **FIX**: Web and WebAssembly builds failed with `Undefined name 'platformViewRegistry'` ([Sub6Resources/flutter_html#1484](https://github.com/Sub6Resources/flutter_html/issues/1484)). Now uses `dart:ui_web`; needs Flutter 3.19 or later.
 - Imports `package:flutter/widgets.dart` instead of the deprecated `material.dart`.


## 3.0.0

 - Graduate package to a stable release. See pre-releases prior to this version for changelog entries.

## 3.0.0-beta.2

 - **FIX**: improve API for ExtensionContext and export marker.dart ([#1273](https://github.com/sub6resources/flutter_html/issues/1273)). ([27e33a95](https://github.com/sub6resources/flutter_html/commit/27e33a955e872d47306db9480f74f6da2e9a028a))
 - **FEAT**: Add WrapperExtension helper ([#1264](https://github.com/sub6resources/flutter_html/issues/1264)). ([2ffa1dda](https://github.com/sub6resources/flutter_html/commit/2ffa1ddabb3f2a660ab85c551255b89fe8a24ab5))

## 3.0.0-beta.1

 - Migrate from `customRender` to `Extension`

 - **FIX**: Change CSSBoxWidget to CssBoxWidget. ([a62449a7](https://github.com/sub6resources/flutter_html/commit/a62449a77c18701a0faf8ffd650f9c535b2d006c))

## 3.0.0-alpha.4

 - **FIX**: Change CSSBoxWidget to CssBoxWidget. (a62449a7)

## [3.0.0-alpha.3] - April 14, 2022:
* Fixed crash when iframe or video tags used unsupported/incorrect height or width

## [3.0.0-alpha.2] - January 5, 2022:
* Initial modularized flutter_html release; use flutter_html_iframe if you need support for the `<iframe>` tag 

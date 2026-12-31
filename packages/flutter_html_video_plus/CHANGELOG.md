## 1.0.3

 - Require video_player 2.7.0 or newer. The add-on uses `VideoPlayerController.networkUrl`, which older versions lack, so the old lower bound let apps resolve a video_player it could not compile against.

## 1.0.2

 - Works with flutter_html_plus 4.0.0.
 - README: add the agent44 footer image.

## 1.0.1

 - First release as `flutter_html_video_plus`, part of [flutter_html_plus](https://pub.dev/packages/flutter_html_plus). Same API as `flutter_html_video` 3.0.0.
 - Imports `package:flutter/widgets.dart` instead of the deprecated `material.dart`.


## 3.0.0

 - Graduate package to a stable release. See pre-releases prior to this version for changelog entries.

## 3.0.0-beta.2

 - **FIX**: improve API for ExtensionContext and export marker.dart ([#1273](https://github.com/sub6resources/flutter_html/issues/1273)). ([27e33a95](https://github.com/sub6resources/flutter_html/commit/27e33a955e872d47306db9480f74f6da2e9a028a))
 - **FEAT**: Add WrapperExtension helper ([#1264](https://github.com/sub6resources/flutter_html/issues/1264)). ([2ffa1dda](https://github.com/sub6resources/flutter_html/commit/2ffa1ddabb3f2a660ab85c551255b89fe8a24ab5))

## 3.0.0-beta.1

 - Migrate from `customRender` to `Extension`

## 3.0.0-alpha.5

 - Update a dependency to the latest release.

## [3.0.0-alpha.4] - April 20, 2022:
* Fixed compilation issue

## [3.0.0-alpha.3] - April 14, 2022:
* Fixed crash when iframe or video tags used unsupported/incorrect height or width

## [3.0.0-alpha.2] - January 5, 2022:
* Initial modularized flutter_html release; use flutter_html_video if you need support for the `<video>` tag

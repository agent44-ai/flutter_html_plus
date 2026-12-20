import 'package:flutter/widgets.dart';
import 'package:flutter_html_plus/src/builtins/image_builtin.dart';
import 'package:flutter_html_plus/src/extension/html_extension.dart';

class ImageExtension extends ImageBuiltIn {
  late final InlineSpan Function(ExtensionContext)? builder;

  /// [ImageExtension] allows you to extend the built-in <img> support by
  /// providing a custom way to render a specific selection of attributes
  /// or providing headers or asset package/bundle specifications.
  ImageExtension({
    super.assetBundle,
    super.assetPackage,
    super.assetSchema = "asset:",
    super.dataEncoding,
    super.fileExtensions,
    super.mimeTypes,
    super.networkDomains,
    super.networkHeaders,
    super.networkSchemas = const {"http", "https"},
    super.handleAssetImages = true,
    super.handleDataImages = true,
    super.handleNetworkImages = true,
    Widget? child,
    Widget Function(ExtensionContext)? builder,
  }) {
    if (child != null) {
      this.builder = (_) => WidgetSpan(child: child);
    } else if (builder != null) {
      this.builder = (context) => WidgetSpan(child: builder.call(context));
    } else {
      // No custom rendering: only the headers, bundle and so on are used.
      this.builder = null;
    }
  }

  /// See [ImageExtension]. The only difference is that this method allows you
  /// to directly pass an InlineSpan through `child` or `builder`, allowing you
  /// to construct more seamless extensions.
  ImageExtension.inline({
    super.assetBundle,
    super.assetPackage,
    super.assetSchema = "asset:",
    super.dataEncoding,
    super.fileExtensions,
    super.mimeTypes,
    super.networkDomains,
    super.networkHeaders,
    super.networkSchemas = const {"http", "https"},
    super.handleAssetImages = true,
    super.handleDataImages = true,
    super.handleNetworkImages = true,
    InlineSpan? child,
    InlineSpan Function(ExtensionContext)? builder,
  }) : assert((child != null) || (builder != null),
            "Either child or builder needs to be provided to ImageExtension.inline") {
    if (child != null) {
      this.builder = (_) => child;
    } else {
      this.builder = builder!;
    }
  }

  @override
  bool matches(ExtensionContext context) {
    if (super.matches(context)) return true;

    // A custom builder can also resolve relative sources such as
    // "/images/a.png", which the built-in renderer can't load.
    final src = context.attributes['src'];
    if (builder == null ||
        !handleNetworkImages ||
        context.elementName != "img" ||
        src == null ||
        src.isEmpty) {
      return false;
    }
    final uri = Uri.tryParse(src);
    return uri != null && !uri.hasScheme && !src.startsWith(assetSchema);
  }

  @override
  InlineSpan build(ExtensionContext context) {
    if (builder != null) {
      return builder!.call(context);
    } else {
      return super.build(context);
    }
  }
}

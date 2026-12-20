import 'package:flutter/widgets.dart';
import 'package:flutter_html_plus/src/css_box_widget.dart';
import 'package:flutter_html_plus/src/tree/styled_element.dart';
import 'package:flutter_html_plus/src/extension/html_extension.dart';
import 'package:flutter_html_plus/src/style.dart';

/// [VerticalAlignBuiltin] handles rendering of sub/sup tags with a vertical
/// alignment off of the normal text baseline
class VerticalAlignBuiltIn extends HtmlExtension {
  const VerticalAlignBuiltIn();

  @override
  Set<String> get supportedTags => {
        "sub",
        "sup",
      };

  @override
  bool matches(ExtensionContext context) {
    return context.styledElement?.style.verticalAlign != null &&
        (context.styledElement!.style.verticalAlign == VerticalAlign.sub ||
            context.styledElement!.style.verticalAlign == VerticalAlign.sup);
  }

  @override
  InlineSpan build(ExtensionContext context) {
    final offset = _getVerticalOffset(context.styledElement!);
    // The text is moved with a Transform, which doesn't change layout. The
    // Padding reserves the space it is moved into, so the shifted text stays
    // inside the line box and isn't cut off by a ClipRect or the next line.
    return WidgetSpan(
      alignment: PlaceholderAlignment.baseline,
      baseline: TextBaseline.alphabetic,
      child: Padding(
        padding: offset > 0
            ? EdgeInsets.only(bottom: offset)
            : EdgeInsets.only(top: -offset),
        child: Transform.translate(
          offset: Offset(0, offset),
          child: CssBoxWidget.withInlineSpanChildren(
            children: context.inlineSpanChildren!,
            style: context.styledElement!.style,
          ),
        ),
      ),
    );
  }

  double _getVerticalOffset(StyledElement tree) {
    switch (tree.style.verticalAlign) {
      case VerticalAlign.sub:
        return tree.style.fontSize!.value / 2.5;
      case VerticalAlign.sup:
        return tree.style.fontSize!.value / -2.5;
      default:
        return 0;
    }
  }
}

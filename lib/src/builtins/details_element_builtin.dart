// Material is only needed for ExpansionTile.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_html_plus/flutter_html_plus.dart';

/// The [DetailsElementBuiltIn] handles the default rendering for the
/// `<details>` html tag
class DetailsElementBuiltIn extends HtmlExtension {
  const DetailsElementBuiltIn();

  @override
  Set<String> get supportedTags => {
        "details",
      };

  @override
  StyledElement prepare(
      ExtensionContext context, List<StyledElement> children) {
    return StyledElement(
      name: context.elementName,
      children: children,
      style: Style(),
      node: context.node,
    );
  }

  @override
  InlineSpan build(ExtensionContext context) {
    final childList = context.builtChildrenMap!;
    final children = childList.values;

    InlineSpan? firstChild = children.isNotEmpty ? children.first : null;
    return WidgetSpan(
      // ExpansionTile carries its own semantics (button, expanded state).
      // Without a container it is merged into the surrounding paragraph and
      // trips a semantics conflict assertion on current Flutter versions.
      child: Semantics(
        container: true,
        // ExpansionTile paints on the nearest Material. Give it its own, so it
        // works without a Scaffold and inside elements with a background.
        child: Material(
          type: MaterialType.transparency,
          child: ExpansionTile(
              key: AnchorKey.of(context.parser.key, context.styledElement!),
              expandedAlignment: Alignment.centerLeft,
              title: childList.keys.isNotEmpty &&
                      childList.keys.first.name == "summary"
                  ? CssBoxWidget.withInlineSpanChildren(
                      children: firstChild == null ? [] : [firstChild],
                      style: context.styledElement!.style,
                    )
                  : const Text("Details"),
              children: [
                CssBoxWidget.withInlineSpanChildren(
                  children: childList.keys.isNotEmpty &&
                          childList.keys.first.name == "summary"
                      ? children.skip(1).toList()
                      : children.toList(),
                  style: context.styledElement!.style,
                ),
              ]),
        ),
      ),
    );
  }
}

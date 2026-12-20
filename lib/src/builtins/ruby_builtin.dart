import 'dart:math';

import 'package:collection/collection.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_html_plus/flutter_html_plus.dart';
import 'package:html/dom.dart' as dom;

/// Handles the rendering of rp, rt, and ruby tags.
class RubyBuiltIn extends HtmlExtension {
  const RubyBuiltIn();

  @override
  Set<String> get supportedTags => {
        "rp",
        "rt",
        "ruby",
      };

  @override
  StyledElement prepare(
      ExtensionContext context, List<StyledElement> children) {
    if (context.elementName == "ruby") {
      return RubyElement(
        element: context.node as dom.Element,
        children: children,
        node: context.node,
      );
    }

    //TODO we'll probably need specific styling for rp and rt
    return StyledElement(
      children: children,
      elementId: context.id,
      elementClasses: context.classes.toList(),
      name: context.elementName,
      node: context.node,
      style: Style(),
    );
  }

  @override
  InlineSpan build(ExtensionContext context) {
    List<Widget> widgets = <Widget>[];
    final rubySize = context.parser.style['rt']?.fontSize?.value ??
        max(9.0, context.styledElement!.style.fontSize!.value / 2);
    final rubyYPos = rubySize + rubySize / 2;
    List<StyledElement> children = [];
    context.styledElement!.children.forEachIndexed((index, element) {
      if (!((element is TextContentElement) &&
          (element.text ?? "").trim().isEmpty &&
          index > 0 &&
          index + 1 < context.styledElement!.children.length &&
          context.styledElement!.children[index - 1] is! TextContentElement &&
          context.styledElement!.children[index + 1] is! TextContentElement)) {
        children.add(element);
      }
    });
    // The base text is everything since the previous <rt>. <rp> holds
    // fallback parentheses for browsers without ruby support, so it is
    // skipped.
    final base = StringBuffer();
    for (var c in children) {
      if (c.name == "rp") continue;
      if (c.name == "rt") {
        if (base.toString().trim().isEmpty) continue;
        final baseText = base.toString().trim();
        base.clear();
        final widget = Stack(
          alignment: Alignment.center,
          children: <Widget>[
            Container(
              alignment: Alignment.bottomCenter,
              child: Center(
                child: Transform(
                  transform: Matrix4.translationValues(0, -(rubyYPos), 0),
                  child: CssBoxWidget(
                    style: c.style,
                    child: Text(
                      c.node.text ?? '',
                      style: c.style
                          .generateTextStyle()
                          .copyWith(fontSize: rubySize),
                    ),
                  ),
                ),
              ),
            ),
            CssBoxWidget(
              style: context.styledElement!.style,
              child: Text(
                baseText,
                style: context.styledElement!.style.generateTextStyle(),
              ),
            ),
          ],
        );
        widgets.add(widget);
      } else {
        base.write(
            c is TextContentElement ? (c.text ?? '') : (c.node.text ?? ''));
      }
    }
    // Base text without an annotation is shown as is.
    if (base.toString().trim().isNotEmpty) {
      widgets.add(Text(
        base.toString().trim(),
        style: context.styledElement!.style.generateTextStyle(),
      ));
    }

    return WidgetSpan(
      alignment: (context.styledElement! as ReplacedElement).alignment,
      baseline: TextBaseline.alphabetic,
      child: Padding(
        padding: EdgeInsets.only(top: rubySize),
        child: Wrap(
          key: AnchorKey.of(context.parser.key, context.styledElement),
          runSpacing: rubySize,
          children: widgets.map((e) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              textBaseline: TextBaseline.alphabetic,
              mainAxisSize: MainAxisSize.min,
              children: [e],
            );
          }).toList(),
        ),
      ),
    );
  }
}

import 'package:flutter/widgets.dart';
import 'package:flutter_html_plus/src/css_box_widget.dart';
import 'package:flutter_html_plus/src/extension/html_extension.dart';
import 'package:flutter_html_plus/src/style.dart';
import 'package:flutter_html_plus/src/tree/styled_element.dart';
import 'package:html/dom.dart' as html;

class TagWrapExtension extends HtmlExtension {
  final Set<String> tagsToWrap;
  final Widget Function(Widget child) builder;

  /// [TagWrapExtension] allows you to easily wrap a specific tag (or tags)
  /// in another element. For example, you could wrap `<table>` in a
  /// `SingleChildScrollView`:
  ///
  /// ```dart
  /// extensions: [
  ///   WrapperExtension(
  ///     tagsToWrap: {"table"},
  ///     builder: (child) {
  ///       return SingleChildScrollView(
  ///         scrollDirection: Axis.horizontal,
  ///         child: child,
  ///       );
  ///     },
  ///   ),
  /// ],
  /// ```
  TagWrapExtension({
    required this.tagsToWrap,
    required this.builder,
  });

  @override
  Set<String> get supportedTags => tagsToWrap;

  @override
  bool matches(ExtensionContext context) {
    switch (context.currentStep) {
      case CurrentStep.preparing:
        return super.matches(context);
      case CurrentStep.preStyling:
      case CurrentStep.preProcessing:
        return false;
      case CurrentStep.building:
        // Only build the wrappers this extension created, so that several
        // TagWrapExtensions can each use their own builder.
        final element = context.styledElement;
        return element is WrapperElement && identical(element.wrapper, this);
    }
  }

  @override
  StyledElement prepare(
      ExtensionContext context, List<StyledElement> children) {
    return WrapperElement(
      wrapper: this,
      child: context.parser.prepareFromExtension(
        context,
        children,
        extensionsToIgnore: {this},
      ),
    );
  }

  @override
  InlineSpan build(ExtensionContext context) {
    final child = CssBoxWidget.withInlineSpanChildren(
      children: context.inlineSpanChildren!,
      style: context.style!,
    );

    return WidgetSpan(
      child: builder.call(child),
    );
  }
}

class WrapperElement extends StyledElement {
  /// The extension that created this wrapper, if any.
  final HtmlExtension? wrapper;

  WrapperElement({
    required StyledElement child,
    this.wrapper,
  }) : super(
          node: html.Element.tag("wrapper-element"),
          style: Style(),
          children: [child],
          name: "[wrapper-element]",
        );
}

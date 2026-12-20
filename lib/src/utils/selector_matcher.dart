// Portions of this file are adapted from `lib/src/query_selector.dart` in the
// Dart `html` package (https://github.com/dart-lang/tools/tree/main/pkgs/html),
// Copyright (c) 2006-2012 The Authors, Google LLC (Dart port).
// Licensed under the MIT license; see the `html` package LICENSE file.
//
// `flutter_html` used to call the top-level `matches()` function from that
// private file. It was removed in `html` 0.15.7, which broke every build. This
// file keeps a local, public-API-only copy of the selector matcher so that
// `flutter_html_plus` no longer depends on `html` internals, and extends it
// with the structural pseudo-classes that the original left unimplemented.

import 'package:csslib/parser.dart' as css;
import 'package:csslib/visitor.dart';
import 'package:html/dom.dart' as dom;

/// Returns true if [element] matches the CSS [selector].
///
/// Invalid or unsupported selectors never match, they do not throw.
bool elementMatchesSelector(dom.Element element, String selector) {
  final group = _parseSelector(selector);
  if (group == null) return false;
  try {
    return _SelectorMatcher().matches(element, group);
  } on UnimplementedError {
    return false;
  } on FormatException {
    return false;
  }
}

/// Parsed selectors are cached, because the same few selectors from the
/// `style` map are matched against every element in the document.
final Map<String, SelectorGroup?> _selectorCache = {};

SelectorGroup? _parseSelector(String selector) {
  if (_selectorCache.containsKey(selector)) return _selectorCache[selector];
  SelectorGroup? group;
  try {
    final errors = <css.Message>[];
    group = css.parseSelectorGroup(selector, errors: errors);
    if (errors.isNotEmpty) group = null;
  } catch (_) {
    group = null;
  }
  if (_selectorCache.length > 512) _selectorCache.clear();
  _selectorCache[selector] = group;
  return group;
}

bool _isWhitespace(int c) =>
    c == 0x09 || c == 0x0A || c == 0x0C || c == 0x0D || c == 0x20;

class _SelectorMatcher extends Visitor {
  dom.Element? _element;

  bool matches(dom.Element element, SelectorGroup selector) {
    _element = element;
    return visitSelectorGroup(selector);
  }

  @override
  bool visitSelectorGroup(SelectorGroup node) =>
      node.selectors.any(visitSelector);

  @override
  bool visitSelector(Selector node) {
    final old = _element;
    var result = true;

    // Selectors are evaluated right to left.
    int? combinator;
    for (final s in node.simpleSelectorSequences.reversed) {
      if (combinator == null) {
        result = s.simpleSelector.visit(this) as bool;
      } else {
        if (combinator == css.TokenKind.COMBINATOR_DESCENDANT) {
          do {
            _element = _element!.parent;
          } while (_element != null && !(s.simpleSelector.visit(this) as bool));
          if (_element == null) result = false;
        } else if (combinator == css.TokenKind.COMBINATOR_TILDE) {
          do {
            _element = _element!.previousElementSibling;
          } while (_element != null && !(s.simpleSelector.visit(this) as bool));
          if (_element == null) result = false;
        }
        combinator = null;
      }

      if (!result) break;

      switch (s.combinator) {
        case css.TokenKind.COMBINATOR_PLUS:
          _element = _element!.previousElementSibling;
          break;
        case css.TokenKind.COMBINATOR_GREATER:
          _element = _element!.parent;
          break;
        case css.TokenKind.COMBINATOR_DESCENDANT:
        case css.TokenKind.COMBINATOR_TILDE:
          combinator = s.combinator;
          break;
        case css.TokenKind.COMBINATOR_NONE:
          break;
        default:
          throw FormatException("'$node' is not a valid selector");
      }

      if (_element == null) {
        result = false;
        break;
      }
    }

    _element = old;
    return result;
  }

  List<dom.Element> _siblings(dom.Element e) {
    final parent = e.parentNode;
    if (parent == null) return [e];
    return parent.nodes.whereType<dom.Element>().toList(growable: false);
  }

  List<dom.Element> _siblingsOfType(dom.Element e) =>
      _siblings(e).where((s) => s.localName == e.localName).toList();

  @override
  bool visitPseudoClassSelector(PseudoClassSelector node) {
    final e = _element!;
    switch (node.name) {
      case 'root':
        return e.localName == 'html' &&
            (e.parentNode == null || e.parentNode is dom.Document);
      case 'empty':
        return !e.nodes.any(
            (n) => n is dom.Element || (n is dom.Text && n.text.isNotEmpty));
      case 'blank':
        return !e.nodes.any((n) =>
            n is dom.Element ||
            (n is dom.Text && n.text.runes.any((r) => !_isWhitespace(r))));
      case 'first-child':
        return e.previousElementSibling == null;
      case 'last-child':
        return e.nextElementSibling == null;
      case 'only-child':
        return e.previousElementSibling == null && e.nextElementSibling == null;
      case 'first-of-type':
        return identical(_siblingsOfType(e).first, e);
      case 'last-of-type':
        return identical(_siblingsOfType(e).last, e);
      case 'only-of-type':
        return _siblingsOfType(e).length == 1;
      case 'link':
      case 'any-link':
        return e.localName == 'a' && e.attributes['href'] != null;
      case 'checked':
        return e.attributes.containsKey('checked') ||
            e.attributes.containsKey('selected');
      case 'disabled':
        return e.attributes.containsKey('disabled');
      case 'enabled':
        return !e.attributes.containsKey('disabled');
      case 'visited':
      case 'hover':
      case 'active':
      case 'focus':
        // There is no browser state, so these never match.
        return false;
    }

    // :before, :after, :first-letter and :first-line can't match elements.
    if (_isLegacyPseudoClass(node.name)) return false;

    throw UnimplementedError(node.name);
  }

  @override
  bool visitPseudoElementSelector(PseudoElementSelector node) {
    if (_isLegacyPseudoClass(node.name)) return false;
    throw UnimplementedError(node.name);
  }

  static bool _isLegacyPseudoClass(String name) => const {
        'before',
        'after',
        'first-line',
        'first-letter',
        'marker'
      }.contains(name);

  @override
  bool visitPseudoElementFunctionSelector(PseudoElementFunctionSelector node) =>
      throw UnimplementedError(node.name);

  @override
  bool visitPseudoClassFunctionSelector(PseudoClassFunctionSelector node) {
    final e = _element!;
    switch (node.name) {
      case 'nth-child':
      case 'nth-last-child':
      case 'nth-of-type':
      case 'nth-last-of-type':
        final formula = _NthFormula.parse(_spanText(node.expression));
        if (formula == null) return false;
        final siblings =
            node.name.endsWith('of-type') ? _siblingsOfType(e) : _siblings(e);
        var index = siblings.indexOf(e);
        if (index < 0) return false;
        if (node.name.startsWith('nth-last')) {
          index = siblings.length - 1 - index;
        }
        return formula.matches(index + 1);
      case 'lang':
        final toMatch = _spanText(node.expression);
        dom.Node? n = e;
        while (n != null) {
          final lang = n.attributes['lang'];
          if (lang != null) {
            return lang == toMatch || lang.startsWith('$toMatch-');
          }
          n = n.parent;
        }
        return false;
    }
    throw UnimplementedError(node.name);
  }

  @override
  bool visitNamespaceSelector(NamespaceSelector node) {
    if (!(node.nameAsSimpleSelector!.visit(this) as bool)) return false;
    if (node.isNamespaceWildcard) return true;
    if (node.namespace == '') return _element!.namespaceUri == null;
    throw UnimplementedError('$node');
  }

  @override
  bool visitElementSelector(ElementSelector node) =>
      node.isWildcard || _element!.localName == node.name.toLowerCase();

  @override
  bool visitIdSelector(IdSelector node) => _element!.id == node.name;

  @override
  bool visitClassSelector(ClassSelector node) =>
      _element!.classes.contains(node.name);

  @override
  bool visitNegationSelector(NegationSelector node) =>
      !(node.negationArg!.visit(this) as bool);

  @override
  bool visitAttributeSelector(AttributeSelector node) {
    final value = _element!.attributes[node.name.toLowerCase()];
    if (value == null) return false;
    if (node.operatorKind == css.TokenKind.NO_MATCH) return true;

    final select = '${node.value}';
    return switch (node.operatorKind) {
      css.TokenKind.EQUALS => value == select,
      css.TokenKind.INCLUDES =>
        value.split(' ').any((v) => v.isNotEmpty && v == select),
      css.TokenKind.DASH_MATCH => value.startsWith(select) &&
          (value.length == select.length || value[select.length] == '-'),
      css.TokenKind.PREFIX_MATCH => value.startsWith(select),
      css.TokenKind.SUFFIX_MATCH => value.endsWith(select),
      css.TokenKind.SUBSTRING_MATCH => value.contains(select),
      _ => throw FormatException("'$node' is not a valid selector"),
    };
  }
}

/// The `An+B` argument of the `:nth-*` pseudo-classes.
class _NthFormula {
  final int a;
  final int b;

  const _NthFormula(this.a, this.b);

  static _NthFormula? parse(String input) {
    final text = input.replaceAll(RegExp(r'\s+'), '').toLowerCase();
    if (text == 'odd') return const _NthFormula(2, 1);
    if (text == 'even') return const _NthFormula(2, 0);
    final plain = int.tryParse(text);
    if (plain != null) return _NthFormula(0, plain);
    final match = RegExp(r'^([+-]?\d*)n([+-]\d+)?$').firstMatch(text);
    if (match == null) return null;
    final aText = match.group(1)!;
    final a = switch (aText) {
      '' || '+' => 1,
      '-' => -1,
      _ => int.parse(aText),
    };
    final b = match.group(2) == null ? 0 : int.parse(match.group(2)!);
    return _NthFormula(a, b);
  }

  /// [position] is 1-based.
  bool matches(int position) {
    if (a == 0) return position == b;
    final n = (position - b) / a;
    return n >= 0 && n == n.truncateToDouble();
  }
}

/// The raw source text of [node]. `span` is nullable on older csslib versions.
String _spanText(TreeNode node) => node.span?.text ?? '';

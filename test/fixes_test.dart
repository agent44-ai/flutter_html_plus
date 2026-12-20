// Material is deprecated in favour of package:material_ui on Flutter 3.47+,
// but still needed here to support older Flutter versions.
// ignore_for_file: deprecated_member_use

// Regression tests for the issues fixed in flutter_html_plus. Upstream issue
// numbers refer to https://github.com/Sub6Resources/flutter_html/issues.

import 'package:flutter/material.dart';
import 'package:flutter_html_plus/flutter_html_plus.dart';
import 'package:flutter_html_plus/src/utils/selector_matcher.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:html/parser.dart' as html_parser;

Future<void> pumpHtml(
  WidgetTester tester,
  String data, {
  Map<String, Style> style = const {},
  List<HtmlExtension> extensions = const [],
}) async {
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(
        child: Html(data: data, style: style, extensions: extensions),
      ),
    ),
  ));
}

/// All rendered text, with widget placeholders removed.
String renderedText(WidgetTester tester) => find
    .byType(RichText)
    .evaluate()
    .map((e) => (e.widget as RichText).text.toPlainText())
    .join('|')
    .replaceAll('\uFFFC', '');

/// The effective style of the first text span containing [needle].
TextStyle? styleOf(WidgetTester tester, String needle) {
  TextStyle? found;
  void walk(InlineSpan span, TextStyle parent) {
    if (found != null || span is! TextSpan) return;
    final merged = parent.merge(span.style);
    if (span.text?.contains(needle) ?? false) {
      found = merged;
      return;
    }
    for (final child in span.children ?? const <InlineSpan>[]) {
      walk(child, merged);
    }
  }

  for (final e in find.byType(RichText).evaluate()) {
    walk((e.widget as RichText).text, const TextStyle());
    if (found != null) break;
  }
  return found;
}

void main() {
  group('selector matching without html internals (#1515, #1522)', () {
    final doc = html_parser.parse('''
      <ul id="list" class="a b">
        <li>one</li><li lang="en-GB">two</li><li>three</li><li>four</li>
      </ul>''');
    final items = doc.querySelectorAll('li');

    test('basic selectors', () {
      expect(elementMatchesSelector(items[0], 'li'), isTrue);
      expect(elementMatchesSelector(items[0], 'ul > li'), isTrue);
      expect(elementMatchesSelector(items[0], '#list li'), isTrue);
      expect(elementMatchesSelector(items[0], '.a.b li'), isTrue);
      expect(elementMatchesSelector(items[0], 'ol li'), isFalse);
      expect(elementMatchesSelector(items[1], 'li + li'), isTrue);
      expect(elementMatchesSelector(items[0], 'li + li'), isFalse);
      expect(elementMatchesSelector(items[1], '[lang|=en]'), isTrue);
      expect(elementMatchesSelector(items[1], ':lang(en)'), isTrue);
    });

    test('structural pseudo-classes (#1036)', () {
      expect(elementMatchesSelector(items[0], 'li:first-child'), isTrue);
      expect(elementMatchesSelector(items[3], 'li:last-child'), isTrue);
      expect(elementMatchesSelector(items[1], 'li:nth-child(2)'), isTrue);
      expect(elementMatchesSelector(items[1], 'li:nth-child(even)'), isTrue);
      expect(elementMatchesSelector(items[2], 'li:nth-child(odd)'), isTrue);
      expect(elementMatchesSelector(items[2], 'li:nth-child(2n+1)'), isTrue);
      expect(elementMatchesSelector(items[3], 'li:nth-last-child(1)'), isTrue);
      expect(elementMatchesSelector(items[0], 'li:first-of-type'), isTrue);
    });

    test('invalid selectors never match and never throw', () {
      expect(elementMatchesSelector(items[0], 'li:hover'), isFalse);
      expect(elementMatchesSelector(items[0], '!!'), isFalse);
      expect(elementMatchesSelector(items[0], 'li:unknown-thing'), isFalse);
    });
  });

  group('lists', () {
    testWidgets('<ol start> and <li value> (#1480)', (tester) async {
      await pumpHtml(tester,
          '<ol start="4"><li>a</li><li>b</li></ol><ol><li>c</li><li value="10">d</li><li>e</li></ol>');
      final text = renderedText(tester);
      expect(text, contains('4.'));
      expect(text, contains('5.'));
      expect(text, contains('10.'));
      expect(text, contains('11.'));
    });

    testWidgets('<ol type>', (tester) async {
      await pumpHtml(tester, '<ol type="a"><li>x</li><li>y</li></ol>');
      expect(renderedText(tester), contains('b.'));
    });

    testWidgets('list-style-type: none removes markers (#1505)',
        (tester) async {
      await pumpHtml(tester, '<ul><li>a</li></ul><ol><li>b</li></ol>', style: {
        'ul': Style(listStyleType: ListStyleType.none),
        'ol': Style(listStyleType: ListStyleType.none),
      });
      final text = renderedText(tester);
      expect(text, isNot(contains('•')));
      expect(text, isNot(contains('1.')));
    });

    testWidgets('<li> outside a list gets a bullet, not "0." (#1389)',
        (tester) async {
      await pumpHtml(tester, '<li>One</li><li>Two</li>');
      final text = renderedText(tester);
      expect(text, isNot(contains('0.')));
      expect(text, contains('•'));
    });
  });

  group('CSS parsing', () {
    testWidgets('@media in <style> does not crash (#1060)', (tester) async {
      await pumpHtml(tester,
          '<style>@media (max-width: 600px) { .a { color: red } } .b { color: blue }</style><div class="a">x</div><div class="b">y</div>');
      expect(tester.takeException(), isNull);
      expect(styleOf(tester, 'y')?.color, const Color(0xFF0000FF));
    });

    testWidgets('invalid font-feature-settings are ignored (#1362, #1380)',
        (tester) async {
      await pumpHtml(tester,
          '<p style="font-feature-settings: normal">a</p><p style="font-feature-settings: \'liga\' 0, \'tnum\'">b</p>');
      expect(tester.takeException(), isNull);
      expect(styleOf(tester, 'b')?.fontFeatures,
          [const FontFeature('liga', 0), const FontFeature('tnum', 1)]);
    });

    testWidgets('nested em font sizes are applied once (#1452)',
        (tester) async {
      await pumpHtml(tester,
          '<h2 style="font-size: 2em"><span style="font-size: 0.5em"><a>text</a></span></h2>');
      expect(styleOf(tester, 'text')?.fontSize, 14);
    });

    testWidgets('line-height in px and unitless (#1367)', (tester) async {
      await pumpHtml(tester,
          '<p style="line-height: 24px; font-size: 16px">px</p><p style="line-height: 1.5">unitless</p>');
      expect(styleOf(tester, 'px')?.height, 1.5);
      expect(styleOf(tester, 'unitless')?.height, 1.5);
    });

    testWidgets('text-indent (#1057)', (tester) async {
      await pumpHtml(tester, '<p style="text-indent: 2em">indented</p>');
      final indent = find.byWidgetPredicate(
          (w) => w is SizedBox && w.width == 28 && w.height == null);
      expect(indent, findsOneWidget);
    });

    testWidgets('percentage width (#1394)', (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 600));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await pumpHtml(tester, '<hr style="width: 50%">',
          style: {'body': Style(margin: Margins.zero)});
      final box = find.byWidgetPredicate((w) =>
          w is Container &&
          w.decoration is BoxDecoration &&
          (w.decoration as BoxDecoration).border != null);
      expect(tester.getSize(box.first).width, 200);
      // <hr> used to fill the available height.
      expect(tester.getSize(find.byType(Html)).height, lessThan(50));
    });
  });

  group('text and whitespace', () {
    testWidgets('styles inside links are kept (#1502, #1478)', (tester) async {
      await pumpHtml(tester,
          '<a href="x">plain <strong>bold</strong> <span style="color: red">red</span></a>');
      expect(styleOf(tester, 'bold')?.fontWeight, FontWeight.bold);
      expect(styleOf(tester, 'red')?.color, const Color(0xFFFF0000));
      expect(styleOf(tester, 'plain')?.decoration, TextDecoration.underline);
    });

    testWidgets('&nbsp; is not trimmed (#1439, #1363)', (tester) async {
      await pumpHtml(tester, '<u>&nbsp; &nbsp;</u>');
      expect(renderedText(tester), contains('\u00A0 \u00A0'));
    });

    testWidgets('space after an empty extension tag is kept (#1498)',
        (tester) async {
      await pumpHtml(tester, 'quick <icon name="Q"></icon> quick', extensions: [
        TagExtension.inline(
          tagsToExtend: {'icon'},
          builder: (context) => TextSpan(text: context.attributes['name']),
        ),
      ]);
      expect(renderedText(tester), contains('quick Q quick'));
    });

    testWidgets('<button> content is shown (#1378)', (tester) async {
      await pumpHtml(tester, '<p>a <button>Click</button> b</p>');
      expect(renderedText(tester), contains('Click'));
    });

    testWidgets('<ruby> with <rp> shows the base text (#1491)', (tester) async {
      await pumpHtml(tester, '<ruby>漢字<rp>(</rp><rt>かんじ</rt><rp>)</rp></ruby>');
      final text = renderedText(tester);
      expect(text, contains('漢字'));
      expect(text, isNot(contains('!rc!')));
      expect(text, isNot(contains('(')));
    });
  });

  group('extensions', () {
    testWidgets('each TagWrapExtension uses its own builder (#1438)',
        (tester) async {
      await pumpHtml(tester, '<p>para</p><div>block</div>', extensions: [
        TagWrapExtension(
          tagsToWrap: {'p'},
          builder: (child) => KeyedSubtree(key: const Key('p'), child: child),
        ),
        TagWrapExtension(
          tagsToWrap: {'div'},
          builder: (child) => KeyedSubtree(key: const Key('div'), child: child),
        ),
      ]);
      expect(find.byKey(const Key('p')), findsOneWidget);
      expect(find.byKey(const Key('div')), findsOneWidget);
    });

    testWidgets('ImageExtension builder handles relative sources (#1318)',
        (tester) async {
      await pumpHtml(tester, '<img src="/images/a.png">', extensions: [
        ImageExtension(
            builder: (context) => Text('image ${context.attributes['src']}')),
      ]);
      expect(find.text('image /images/a.png'), findsOneWidget);
    });

    testWidgets('ImageExtension without a builder does not throw',
        (tester) async {
      await pumpHtml(tester, '<img src="https://example.com/a.png" alt="alt">',
          extensions: [
            ImageExtension(networkHeaders: const {'x': 'y'})
          ]);
      expect(tester.takeException(), isNull);
    });

    testWidgets('<details> renders without a semantics assertion',
        (tester) async {
      await pumpHtml(
          tester, '<details><summary>Title</summary><p>Body</p></details>');
      expect(tester.takeException(), isNull);
      expect(find.text('Title', findRichText: true), findsOneWidget);
    });

    testWidgets('a zero-width first frame does not throw', (tester) async {
      // Android can lay out the first frame with a zero-width window.
      await tester.pumpWidget(Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 0,
            child: Html(data: '<p>Text</p><ul><li>Item</li></ul>'),
          ),
        ),
      ));
      expect(tester.takeException(), isNull);
    });

    testWidgets('<details> works inside a coloured element without a Scaffold',
        (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: ColoredBox(
          color: const Color(0xFF000000),
          child: Html(
              data: '<div style="background-color:#222"><details>'
                  '<summary>Title</summary><p>Body</p></details></div>'),
        ),
      ));
      expect(tester.takeException(), isNull);
      expect(find.text('Title', findRichText: true), findsOneWidget);
    });
  });
}

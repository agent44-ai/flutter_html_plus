// Renders the README screenshots. Not part of the test suite.
// ignore_for_file: deprecated_member_use
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_html_all_plus/flutter_html_all_plus.dart';
import 'package:flutter_html_plus/flutter_html_plus.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> font(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final p in paths) {
    loader.addFont(
        Future.value(ByteData.view(File(p).readAsBytesSync().buffer)));
  }
  await loader.load();
}

const out = '/tmp/readme_shots';

Future<void> capture(WidgetTester tester, String name, Size size, Widget w) async {
  await tester.binding.setSurfaceSize(size);
  tester.view.devicePixelRatio = 1;
  final key = GlobalKey();
  await tester.pumpWidget(MaterialApp(
    debugShowCheckedModeBanner: false,
    home: Material(child: RepaintBoundary(key: key, child: w)),
  ));
  await tester.pumpAndSettle();
  await tester.runAsync(() async {
    final b = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final img = await b.toImage(pixelRatio: 3);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    Directory(out).createSync(recursive: true);
    File('$out/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

// ---------------------------------------------------------------- iOS help
const helpHtml = '''
<p class="crumb">Billing · 3 min read</p>
<h1>Choosing a plan</h1>
<p class="lead">Every plan includes the full editor. Pick the one that fits <b>how many people</b> will use it.</p>
<table>
<thead><tr><th>Plan</th><th>Seats</th><th>Price</th></tr></thead>
<tbody>
<tr><td><b>Starter</b></td><td>1</td><td>Free</td></tr>
<tr><td><b>Team</b></td><td>Up to 10</td><td>\$12<sup>/mo</sup></td></tr>
<tr><td><b>Business</b></td><td>Unlimited</td><td>\$29<sup>/mo</sup></td></tr>
</tbody>
</table>
<div class="tip"><b>Tip:</b> switch to yearly billing and save 20%. Prices exclude tax<sup>1</sup>.</div>
<h3>Changing plans</h3>
<ol>
<li>Open <b>Settings</b> and tap <b>Billing</b>.</li>
<li>Choose a new plan. You only pay the difference.</li>
<li>Seats update straight away.</li>
</ol>
<p class="foot"><sup>1</sup> Tax is added at checkout.</p>
<h3>Related</h3>
<ul class="rel">
<li><a href="#">Add or remove seats</a></li>
<li><a href="#">Download past invoices</a></li>
<li><a href="#">Cancel your subscription</a></li>
</ul>
''';

Widget iosHelp() {
  const ink = Color(0xFF1C1C1E);
  return Container(
    color: Colors.white,
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: 59),
      SizedBox(
        height: 44,
        child: Row(children: const [
          SizedBox(width: 8),
          Icon(Icons.arrow_back_ios_new, size: 20, color: Color(0xFF007AFF)),
          SizedBox(width: 4),
          Text('Help',
              style: TextStyle(
                  fontFamily: 'Inter', fontSize: 17, color: Color(0xFF007AFF))),
        ]),
      ),
      Expanded(
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: Html(
            data: helpHtml,
            extensions: const [TableHtmlExtension()],
            style: {
              'body': Style(
                  fontFamily: 'Inter',
                  color: ink,
                  margin: Margins.symmetric(horizontal: 20, vertical: 4),
                  fontSize: FontSize(15),
                  lineHeight: const LineHeight(1.45)),
              '.crumb': Style(
                  color: const Color(0xFF8E8E93),
                  fontSize: FontSize(13),
                  margin: Margins.only(bottom: 4)),
              'h1': Style(
                  fontSize: FontSize(30),
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.6,
                  lineHeight: const LineHeight(1.15),
                  margin: Margins.only(top: 0, bottom: 10)),
              '.lead': Style(
                  color: const Color(0xFF3A3A3C), margin: Margins.only(bottom: 14)),
              'table': Style(margin: Margins.only(bottom: 14)),
              'th': Style(
                  padding: HtmlPaddings.symmetric(horizontal: 12, vertical: 9),
                  color: const Color(0xFF6E6E73),
                  fontSize: FontSize(12),
                  fontWeight: FontWeight.w600,
                  textTransform: TextTransform.uppercase,
                  border: const Border(
                      bottom: BorderSide(color: Color(0xFFD1D1D6)))),
              'td': Style(
                  padding: HtmlPaddings.symmetric(horizontal: 12, vertical: 10),
                  fontSize: FontSize(14),
                  border: const Border(
                      bottom: BorderSide(color: Color(0xFFE5E5EA)))),
              'tbody tr:nth-child(2) td': Style(
                  backgroundColor: const Color(0xFFE8F1FF)),
              'sup': Style(color: const Color(0xFF6E6E73)),
              '.tip': Style(
                  backgroundColor: const Color(0xFFFFF4D6),
                  padding: HtmlPaddings.all(12),
                  border: const Border(
                      left: BorderSide(color: Color(0xFFFFB800), width: 4)),
                  fontSize: FontSize(14),
                  margin: Margins.only(bottom: 6)),
              'h3': Style(
                  fontSize: FontSize(19),
                  fontWeight: FontWeight.w700,
                  margin: Margins.only(top: 14, bottom: 4)),
              'li': Style(margin: Margins.only(bottom: 4)),
              'ol': Style(margin: Margins.only(bottom: 10)),
              '.foot': Style(
                  fontSize: FontSize(13), color: const Color(0xFF6E6E73)),
              '.rel': Style(
                  listStyleType: ListStyleType.none,
                  padding: HtmlPaddings.zero),
              '.rel li': Style(
                  padding: HtmlPaddings.symmetric(vertical: 10),
                  margin: Margins.zero,
                  border: const Border(
                      bottom: BorderSide(color: Color(0xFFE5E5EA)))),
              'a': Style(
                  color: const Color(0xFF007AFF),
                  textDecoration: TextDecoration.none,
                  fontWeight: FontWeight.w500),
            },
          ),
        ),
      ),
    ]),
  );
}

// ---------------------------------------------------------- Android recipe
const recipeHtml = '''
<div class="hero"></div>
<h2>Lemon butter pasta</h2>
<p class="meta"><b>Serves 2</b> · 20 min · <i>weeknight easy</i></p>
<p class="intro">Bright, buttery and done before the water's even thought about it. Zest the lemon <u>before</u> you juice it.</p>
<h4>INGREDIENTS</h4>
<ul>
<li>200 g spaghetti</li>
<li>2 tbsp butter</li>
<li>1 lemon, zest and juice</li>
<li>Parmesan, to serve
  <ul><li>or pecorino</li></ul>
</li>
</ul>
<h4>METHOD</h4>
<ol>
<li>Boil the pasta in well salted water.</li>
<li>Melt the butter with the zest over low heat.</li>
<li>Toss with the juice, cheese and a splash of pasta water.</li>
</ol>
<p class="note">Keep <span class="code">1 cup</span> of pasta water. It makes the sauce glossy.</p>
''';

Widget androidRecipe() {
  const purple = Color(0xFF6750A4);
  return Container(
    color: const Color(0xFFFEF7FF),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: 36),
      SizedBox(
        height: 64,
        child: Row(children: const [
          SizedBox(width: 16),
          Icon(Icons.arrow_back, size: 24, color: Color(0xFF1D1B20)),
          SizedBox(width: 24),
          Text('Recipe',
              style: TextStyle(
                  fontFamily: 'Roboto', fontSize: 22, color: Color(0xFF1D1B20))),
          Spacer(),
          Icon(Icons.bookmark_border, size: 24, color: Color(0xFF49454F)),
          SizedBox(width: 20),
          Icon(Icons.share_outlined, size: 24, color: Color(0xFF49454F)),
          SizedBox(width: 16),
        ]),
      ),
      Expanded(
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: Html(
            data: recipeHtml,
            extensions: [
              TagExtension(
                tagsToExtend: {'div'},
                builder: (c) => c.classes.contains('hero')
                    ? Container(
                        height: 170,
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          gradient: const RadialGradient(
                            center: Alignment(-0.3, -0.4),
                            radius: 1.2,
                            colors: [Color(0xFFFFE9A8), Color(0xFFF4A259), Color(0xFFE76F51)],
                            stops: [0.0, 0.45, 1.0],
                          ),
                        ),
                        child: const Center(
                          child: Icon(Icons.restaurant_menu,
                              size: 56, color: Color(0xCCFFFFFF)),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
            style: {
              'body': Style(
                  fontFamily: 'Roboto',
                  color: const Color(0xFF1D1B20),
                  margin: Margins.symmetric(horizontal: 16, vertical: 0),
                  fontSize: FontSize(15),
                  lineHeight: const LineHeight(1.45)),
              'h2': Style(
                  fontSize: FontSize(26),
                  fontWeight: FontWeight.w500,
                  margin: Margins.only(top: 0, bottom: 4)),
              '.meta': Style(
                  color: const Color(0xFF49454F),
                  fontSize: FontSize(14),
                  margin: Margins.only(bottom: 10)),
              '.intro': Style(
                  textIndent: Length(18),
                  color: const Color(0xFF49454F),
                  margin: Margins.only(bottom: 14)),
              'h4': Style(
                  color: purple,
                  fontSize: FontSize(12.5),
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                  margin: Margins.only(top: 4, bottom: 4)),
              'ul': Style(margin: Margins.only(bottom: 12)),
              'ol': Style(margin: Margins.only(bottom: 12)),
              'li': Style(margin: Margins.only(bottom: 3)),
              'li::marker': Style(color: purple, fontWeight: FontWeight.w600),
              'ul ul li': Style(color: const Color(0xFF79747E)),
              '.note': Style(
                  backgroundColor: const Color(0xFFEADDFF),
                  padding: HtmlPaddings.all(12),
                  fontSize: FontSize(14)),
              '.code': Style(
                  fontFamily: 'JetBrains Mono',
                  fontSize: FontSize(13),
                  color: purple),
            },
          ),
        ),
      ),
    ]),
  );
}

// ------------------------------------------------------- iOS release notes
const notesHtml = '''
<p class="tag">WHAT'S NEW · VERSION 4.2</p>
<h1>Faster sync, cleaner notes</h1>
<p>Notes now sync in <b>under a second</b> and work offline. Here's what changed:</p>
<ul class="changes">
<li><span class="new">NEW</span> Offline mode for every notebook</li>
<li><span class="new">NEW</span> Formulas like H<sub>2</sub>O and E = mc<sup>2</sup></li>
<li><span class="fix">FIXED</span> Checklists keep their order</li>
<li><span class="fix">FIXED</span> Pasted links keep their style</li>
</ul>
<blockquote>“Sync went from noticeable to invisible.” <i>— beta tester</i></blockquote>
<p>Use <code>⌘K</code> to jump to any note, or <a href="#">see the full changelog</a>.</p>
<details><summary>Known issues</summary><p>Large PDFs may take a moment to preview.</p></details>
<p class="small">Thanks to everyone in the beta. Keep the feedback coming from <b>Settings → Send feedback</b>.</p>
''';

Widget iosNotes() {
  const bg = Color(0xFF000000);
  const ink = Color(0xFFF2F2F7);
  return Container(
    color: bg,
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: 59),
      SizedBox(
        height: 44,
        child: Row(children: const [
          SizedBox(width: 8),
          Icon(Icons.arrow_back_ios_new, size: 20, color: Color(0xFFFFD60A)),
          SizedBox(width: 4),
          Text('Updates',
              style: TextStyle(
                  fontFamily: 'Inter', fontSize: 17, color: Color(0xFFFFD60A))),
        ]),
      ),
      Expanded(
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: Html(
            data: notesHtml,
            style: {
              'body': Style(
                  fontFamily: 'Inter',
                  color: ink,
                  margin: Margins.symmetric(horizontal: 20, vertical: 4),
                  fontSize: FontSize(15),
                  lineHeight: const LineHeight(1.45)),
              '.tag': Style(
                  color: const Color(0xFFFFD60A),
                  fontSize: FontSize(12),
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.8,
                  margin: Margins.only(bottom: 6)),
              'h1': Style(
                  fontSize: FontSize(28),
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                  lineHeight: const LineHeight(1.15),
                  margin: Margins.only(top: 0, bottom: 10)),
              'p': Style(color: const Color(0xFFD1D1D6)),
              '.changes': Style(
                  listStyleType: ListStyleType.none,
                  padding: HtmlPaddings.zero,
                  margin: Margins.only(bottom: 14)),
              '.changes li': Style(
                  backgroundColor: const Color(0xFF1C1C1E),
                  padding: HtmlPaddings.symmetric(horizontal: 12, vertical: 10),
                  margin: Margins.only(bottom: 1),
                  color: ink),
              '.changes li:first-child': Style(
                  border: const Border(
                      top: BorderSide(color: Color(0xFF1C1C1E)))),
              '.new': Style(
                  color: const Color(0xFF30D158),
                  fontSize: FontSize(11),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6),
              '.fix': Style(
                  color: const Color(0xFF64D2FF),
                  fontSize: FontSize(11),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6),
              'blockquote': Style(
                  margin: Margins.only(left: 0, right: 0, bottom: 14),
                  padding: HtmlPaddings.only(left: 14),
                  border: const Border(
                      left: BorderSide(color: Color(0xFFFFD60A), width: 3)),
                  fontSize: FontSize(17),
                  color: ink),
              'blockquote i': Style(
                  fontSize: FontSize(14), color: const Color(0xFF8E8E93)),
              'code': Style(
                  fontFamily: 'JetBrains Mono',
                  backgroundColor: const Color(0xFF2C2C2E),
                  color: const Color(0xFFFFD60A),
                  fontSize: FontSize(13)),
              'a': Style(
                  color: const Color(0xFFFFD60A),
                  textDecoration: TextDecoration.none,
                  fontWeight: FontWeight.w500),
              'summary': Style(fontWeight: FontWeight.w600, color: ink),
              'details p': Style(color: const Color(0xFF8E8E93)),
              '.small': Style(
                  fontSize: FontSize(13), color: const Color(0xFF8E8E93)),
            },
          ),
        ),
      ),
    ]),
  );
}

void main() {
  setUpAll(() async {
    const inter = '/usr/share/fonts/opentype/inter';
    await font('Inter', [
      for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold', 'Italic'])
        '$inter/Inter-$w.otf'
    ]);
    const rob = '/home/user/sdk/flutter/bin/cache/artifacts/material_fonts';
    await font('Roboto', [
      for (final w in ['Regular', 'Medium', 'Bold', 'Italic'])
        '$rob/Roboto-$w.ttf'
    ]);
    await font('MaterialIcons', ['$rob/MaterialIcons-Regular.otf']);
    await font('JetBrains Mono', [
      '/usr/share/fonts/truetype/jetbrains-mono/JetBrainsMono-Regular.ttf',
      '/usr/share/fonts/truetype/jetbrains-mono/JetBrainsMono-Medium.ttf',
    ]);
    final emoji = Process.runSync('fc-match', ['-f', '%{file}', 'Noto Color Emoji']).stdout as String;
    await font('Emoji', [emoji]);
  });

  testWidgets('ios help', (t) => capture(t, 'ios_help', const Size(393, 852), iosHelp()));
  testWidgets('android recipe', (t) => capture(t, 'android_recipe', const Size(412, 915), androidRecipe()));
  testWidgets('ios notes', (t) => capture(t, 'ios_notes', const Size(393, 852), iosNotes()));
}

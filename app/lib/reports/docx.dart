import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import 'report.dart';

/// Small ECMA-376 package. User text is always escaped into text nodes.
/// All relationships are internal. No templates, macros or remote images.
Uint8List buildDocx(Report r, Uint8List logo, Uint8List art, Uint8List? glyph) {
  final archive = Archive();
  final t = r.t;
  const rel =
      'http://schemas.openxmlformats.org/officeDocument/2006/relationships';
  const w = 'http://schemas.openxmlformats.org/wordprocessingml/2006/main';
  const package =
      'http://schemas.openxmlformats.org/package/2006/relationships';
  const xml = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>';
  const escape = HtmlEscape(HtmlEscapeMode.element);
  void add(String name, String s) =>
      archive.addFile(ArchiveFile.string(name, '$xml$s'));
  add(
    '[Content_Types].xml',
    '''<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
<Default Extension="xml" ContentType="application/xml"/>
<Default Extension="png" ContentType="image/png"/>
<Default Extension="jpg" ContentType="image/jpeg"/>
<Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>
<Override PartName="/word/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/>
</Types>''',
  );
  add('_rels/.rels', '''<Relationships xmlns="$package">
<Relationship Id="rId1" Type="$rel/officeDocument" Target="word/document.xml"/>
</Relationships>''');
  add('word/_rels/document.xml.rels', '''<Relationships xmlns="$package">
<Relationship Id="rId1" Type="$rel/styles" Target="styles.xml"/>
<Relationship Id="rId2" Type="$rel/image" Target="media/logo.png"/>
<Relationship Id="rId3" Type="$rel/image" Target="media/print.jpg"/>
${glyph == null ? '' : '<Relationship Id="rId4" Type="$rel/image" Target="media/trigram.png"/>'}
</Relationships>''');
  archive.addFile(ArchiveFile.bytes('word/media/logo.png', logo));
  archive.addFile(ArchiveFile.bytes('word/media/print.jpg', art));
  if (glyph != null) {
    archive.addFile(ArchiveFile.bytes('word/media/trigram.png', glyph));
  }
  final lang = {'en': 'en-GB', 'de': 'de-DE', 'ro': 'ro-RO'}[t.code];
  String style(
    String id,
    String name,
    int size,
    String color,
    int before,
    int after, {
    int? outline,
  }) =>
      '''<w:style w:type="paragraph" w:styleId="$id" ${id == 'Normal' ? 'w:default="1"' : ''}>
<w:name w:val="$name"/>${id == 'Normal' ? '' : '<w:basedOn w:val="Normal"/>'}<w:next w:val="Normal"/><w:qFormat/>
<w:pPr>${outline == null ? '' : '<w:keepNext/>'}<w:keepLines/><w:spacing w:before="$before" w:after="$after" w:line="270" w:lineRule="auto"/>${outline == null ? '' : '<w:outlineLvl w:val="$outline"/>'}</w:pPr>
<w:rPr><w:rFonts w:ascii="Calibri" w:hAnsi="Calibri"/>${outline != null || id == 'Title' ? '<w:b/>' : ''}<w:color w:val="$color"/><w:sz w:val="$size"/><w:lang w:val="$lang"/></w:rPr>
</w:style>''';
  add('word/styles.xml', '''<w:styles xmlns:w="$w">
${style('Normal', 'Normal', 22, '142941', 0, 120)}
${style('Title', 'Title', 42, '000000', 60, 160)}
${style('Heading1', 'heading 1', 31, '183A57', 180, 95, outline: 0)}
${style('Heading2', 'heading 2', 25, '814609', 130, 55, outline: 1)}
${style('Compact', 'Compact', 21, '142941', 20, 35)}
</w:styles>''');
  String p(
    String value, {
    String style = 'Normal',
    bool page = false,
    bool center = false,
    bool strong = false,
  }) =>
      '<w:p><w:pPr><w:pStyle w:val="$style"/>${page ? '<w:pageBreakBefore/>' : ''}${center ? '<w:jc w:val="center"/>' : ''}</w:pPr>'
      '<w:r><w:rPr>${strong ? '<w:b/>' : ''}</w:rPr><w:t xml:space="preserve">${escape.convert(value)}</w:t></w:r></w:p>';
  String h(String s, {bool page = false}) =>
      p(s, style: 'Heading1', page: page);
  String picture(int id, String name, int cx, int cy) =>
      '''<w:p><w:pPr><w:keepNext/></w:pPr><w:r><w:drawing>
<wp:inline distT="0" distB="0" distL="0" distR="0"><wp:extent cx="$cx" cy="$cy"/>
<wp:docPr id="$id" name="Image $id" descr="${const HtmlEscape().convert(name)}"/>
<a:graphic><a:graphicData uri="http://schemas.openxmlformats.org/drawingml/2006/picture">
<pic:pic><pic:nvPicPr><pic:cNvPr id="$id" name="Illustration $id"/><pic:cNvPicPr/></pic:nvPicPr>
<pic:blipFill><a:blip r:embed="rId$id"/><a:stretch><a:fillRect/></a:stretch></pic:blipFill>
<pic:spPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="$cx" cy="$cy"/></a:xfrm><a:prstGeom prst="rect"><a:avLst/></a:prstGeom></pic:spPr>
</pic:pic></a:graphicData></a:graphic></wp:inline></w:drawing></w:r></w:p>''';
  String table(List<List<String>> rows, {bool grid = false}) {
    final width = grid ? 920 : 4600;
    final out = StringBuffer(
      '<w:tbl><w:tblPr><w:tblW w:w="${width * rows.first.length}" w:type="dxa"/><w:tblLayout w:type="fixed"/><w:tblCellMar><w:left w:w="110" w:type="dxa"/><w:right w:w="110" w:type="dxa"/></w:tblCellMar></w:tblPr><w:tblGrid>',
    );
    for (final _ in rows.first) {
      out.write('<w:gridCol w:w="$width"/>');
    }
    out.write('</w:tblGrid>');
    for (final (i, row) in rows.indexed) {
      out.write('<w:tr><w:trPr><w:cantSplit/></w:trPr>');
      for (final (j, cell) in row.indexed) {
        final highlight = grid ? cell == '${r.n}' : j == 0;
        final bg = highlight
            ? 'FBE7C1'
            : (i + j) % 2 == 0
            ? 'E4EFF4'
            : 'F5F9FA';
        final content = glyph != null && cell == r.trigram
            ? picture(4, '${t("trigram")} ${r.trigram}', 207000, 186000)
            : p(cell, style: 'Compact', strong: highlight, center: grid);
        out.write(
          '<w:tc><w:tcPr><w:tcW w:w="$width" w:type="dxa"/><w:shd w:val="clear" w:fill="$bg"/></w:tcPr>$content</w:tc>',
        );
      }
      out.write('</w:tr>');
    }
    out.write('</w:tbl>');
    return out.toString();
  }

  final body = [
    picture(2, r.imprint, 380000, 380000),
    p(r.imprint, style: 'Compact'),
    p(r.title, style: 'Title'),
    if (r.person.name.isNotEmpty) p(r.person.name, strong: true),
    if (r.future) p(t('future'), strong: true),
    picture(3, r.subject, 3600000, 2400000),
    h(r.subject),
    table([
      for (final e in r.facts.entries) [t(e.key), e.value],
    ]),
    h(t('calculation'), page: true),
    p(r.boundary),
    if (r.date.adjusted == 0) p(t('zero')),
    p(t('digitMethod')),
    for (final s in r.steps) p(s, style: 'Compact', strong: true),
    p(t('modulo')),
    h(t('square')),
    table([
      for (final row in r.grid) [for (final n in row) '$n'],
    ], grid: true),
    p(
      '${t.cell(r.data.square, r.n)}    /    ${t('opposite')}    ${r.opposite}',
    ),
    h(t('cycle')),
    p(r.cycle, strong: true),
    p(r.extras['periodicity']!),
    p(t('yearNote')),
    p(t('boundary')),
    h(t('chapterTwo'), page: true),
    p(t('interpretation')),
    for (final (i, k) in t.sections.indexed) ...[
      if (i == 7) h(t('chapterThree'), page: true),
      p(t(k), style: 'Heading2'),
      p(t.section(r.n, k)),
    ],
    h(t('context')),
    p(t('history')),
    p(t('attribution')),
    p(t('disclaimer'), strong: true),
  ].join();
  add('word/document.xml', '''<w:document xmlns:w="$w" xmlns:r="$rel"
xmlns:wp="http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing"
xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main"
xmlns:pic="http://schemas.openxmlformats.org/drawingml/2006/picture">
<w:body>$body<w:sectPr><w:pgSz w:w="11906" w:h="16838"/>
<w:pgMar w:top="990" w:right="1180" w:bottom="990" w:left="1180" w:header="450" w:footer="450" w:gutter="0"/></w:sectPr>
</w:body></w:document>''');
  return ZipEncoder().encodeBytes(archive);
}

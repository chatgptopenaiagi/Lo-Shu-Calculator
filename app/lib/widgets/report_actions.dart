import 'dart:io';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

import '../core/session.dart';
import '../mathematics/square.dart';
import '../reports/report.dart';
import '../services/files.dart';
import 'layout.dart';

class ReportActions extends StatefulWidget {
  const ReportActions(this.person, {super.key});
  final Person person;
  @override
  State<ReportActions> createState() => _ReportActionsState();
}

class _ReportActionsState extends State<ReportActions> {
  bool busy = false;
  Future<String?> format() async {
    final t = context.words;
    return showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(t('save')),
        scrollable: true,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t('exportHelp')),
            gap,
            ActionsRow([
              for (final f in Report.formats)
                OutlinedButton(
                  key: Key('export-$f'),
                  onPressed: () => Navigator.pop(c, f),
                  child: Text(f.toUpperCase()),
                ),
            ]),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: Text(t('cancel')),
          ),
        ],
      ),
    );
  }

  Future<void> run(String task) async {
    if (busy) return;
    final t = context.words;
    final s = context.state;
    final snapshot = s.generation;
    final report = Report(context.data, t, widget.person);
    final kind = task == 'save' ? await format() : 'pdf';
    if (kind == null || !mounted) return;
    setState(() => busy = true);
    try {
      final bytes = await report.export(kind);
      if (!mounted || s.generation != snapshot) return;
      if (task == 'print') {
        await showDialog<void>(
          context: context,
          builder: (_) => _Preview(bytes),
        );
      } else if (task == 'share' && Platform.isAndroid) {
        await ReportFiles.share(bytes);
      } else {
        if (task == 'share') message(context, t('shareNote'));
        final done = await ReportFiles.save(bytes, kind);
        if (mounted && done) message(context, t('saved'));
      }
    } catch (_) {
      if (mounted) {
        message(context, t(task == 'print' ? 'errorPrint' : 'errorExport'));
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.words;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ActionsRow([
          ActionLink(
            t('save'),
            Icons.save_alt_rounded,
            busy ? null : () => run('save'),
            key: const Key('save'),
            primary: true,
          ),
          ActionLink(
            t('print'),
            Icons.print_outlined,
            busy ? null : () => run('print'),
            key: const Key('print'),
          ),
          ActionLink(
            t(Platform.isAndroid ? 'share' : 'shareDesktop'),
            Icons.ios_share_rounded,
            busy ? null : () => run('share'),
            key: const Key('share'),
          ),
        ]),
        if (busy) ...[
          smallGap,
          Semantics(liveRegion: true, child: Caption(t('wait'))),
        ],
      ],
    );
  }
}

class _Preview extends StatefulWidget {
  const _Preview(this.bytes);
  final Uint8List bytes;
  @override
  State<_Preview> createState() => _PreviewState();
}

class _PreviewState extends State<_Preview> {
  late final images = Printing.raster(
    widget.bytes,
    dpi: 115,
  ).map((page) => PdfRasterImage(page)).toList();
  bool printing = false;
  double zoom = 1;
  Future<void> printDocument() async {
    final t = context.words;
    setState(() => printing = true);
    try {
      await Printing.layoutPdf(
        onLayout: (_) => widget.bytes,
        format: PdfPageFormat.a4,
        dynamicLayout: false,
        name: 'Lo-Shu.pdf',
      );
    } catch (_) {
      if (mounted) message(context, t('errorPrint'));
    } finally {
      if (mounted) setState(() => printing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.words;
    return Dialog(
      insetPadding: const EdgeInsets.all(14),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 870),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      t('preview'),
                      style: context.type.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                    tooltip: t('close'),
                  ),
                ],
              ),
              smallGap,
              Expanded(
                child: FutureBuilder(
                  future: images,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Center(child: Text(t('errorPrint')));
                    }
                    if (!snapshot.hasData) {
                      return Center(
                        child: CircularProgressIndicator(
                          semanticsLabel: t('wait'),
                        ),
                      );
                    }
                    final pages = snapshot.data!;
                    return LayoutBuilder(
                      builder: (context, b) => SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        primary: false,
                        child: SizedBox(
                          width: b.maxWidth * zoom,
                          child: ListView.separated(
                            primary: false,
                            itemCount: pages.length,
                            itemBuilder: (context, i) => ColoredBox(
                              color: Colors.white,
                              child: Image(
                                image: pages[i],
                                semanticLabel: '${t('page')} ${i + 1}',
                              ),
                            ),
                            separatorBuilder: (_, _) => gap,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              smallGap,
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    tooltip: t('zoomOut'),
                    onPressed: zoom <= 1
                        ? null
                        : () => setState(() => zoom -= .5),
                    icon: const Icon(Icons.zoom_out),
                  ),
                  IconButton(
                    tooltip: t('zoomIn'),
                    onPressed: zoom >= 3
                        ? null
                        : () => setState(() => zoom += .5),
                    icon: const Icon(Icons.zoom_in),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: ActionLink(
                      t('print'),
                      Icons.print_outlined,
                      printing ? null : printDocument,
                      primary: true,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

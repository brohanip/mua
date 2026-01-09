import 'dart:io';

import 'package:flutter/material.dart';

class BeforeAfterViewer extends StatelessWidget {
  const BeforeAfterViewer({super.key, required this.title, this.before, required this.after});

  final String title;
  final String? before;
  final String after;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints c) {
          final bool sideBySide = c.maxWidth >= 700;
          final List<Widget> children = <Widget>[
            _Pane(label: 'Before', path: before),
            _Pane(label: 'After', path: after),
          ];
          if (sideBySide) {
            return Row(
              children: <Widget>[
                Expanded(child: children[0]),
                Expanded(child: children[1]),
              ],
            );
          }
          return PageView(
            children: children,
          );
        },
      ),
    );
  }
}

class _Pane extends StatelessWidget {
  const _Pane({required this.label, this.path});
  final String label;
  final String? path;

  @override
  Widget build(BuildContext context) {
    final Widget content;
    if (path == null || !File(path!).existsSync()) {
      content = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(Icons.image_not_supported_rounded, size: 48),
            const SizedBox(height: 8),
            Text('Tidak ada $label'),
          ],
        ),
      );
    } else {
      content = InteractiveViewer(
        minScale: 0.5,
        maxScale: 4,
        child: Image.file(File(path!), fit: BoxFit.contain),
      );
    }
    return Column(
      children: <Widget>[
        Container(
          width: double.infinity,
          color: Colors.black.withOpacity(0.05),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
        ),
        Expanded(child: content),
      ],
    );
  }
}



import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/notebook_provider.dart';

class AttachmentPreview extends StatefulWidget {
  final String path;
  const AttachmentPreview(this.path, {super.key});

  @override
  State<AttachmentPreview> createState() => _AttachmentPreviewState();
}

class _AttachmentPreviewState extends State<AttachmentPreview> {
  late Future<Uint8List> image = load();

  Future<Uint8List> load() =>
      context.read<NotebookProvider>().downloadImage(widget.path);

  @override
  void didUpdateWidget(AttachmentPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.path != widget.path) image = load();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List>(
      future: image,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const LinearProgressIndicator();
        }
        if (!snapshot.hasData) {
          return TextButton(
            onPressed: () => setState(() => image = load()),
            child: const Text('Could not load image. Retry'),
          );
        }
        return Image.memory(
          snapshot.data!,
          fit: BoxFit.contain,
          cacheWidth: 1200,
          errorBuilder: (_, _, _) => const Text('Invalid image'),
        );
      },
    );
  }
}

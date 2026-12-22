import 'package:flutter/material.dart';

/// A thumbnail that opens the full photo, with pinch to zoom.
class HistoryPhoto extends StatelessWidget {
  const HistoryPhoto({super.key, required this.url, required this.label});

  final String url;
  final String label;

  static Widget _error(BuildContext context, Object _, StackTrace? _) {
    return ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const Center(child: Icon(Icons.broken_image_outlined)),
    );
  }

  void _open(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text(label)),
          body: InteractiveViewer(
            maxScale: 5,
            child: Center(child: Image.network(url, errorBuilder: _error)),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => _open(context),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox.square(
                dimension: 80,
                child: Image.network(
                  url,
                  fit: BoxFit.cover,
                  cacheWidth: 240,
                  errorBuilder: _error,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(label, style: Theme.of(context).textTheme.labelSmall),
          ],
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import '../services/pocketbase_service.dart';

/// A thumbnail that opens the full photo, with pinch to zoom. [url] points to a
/// private file, so a short-lived token is added when loading it.
class HistoryPhoto extends StatelessWidget {
  const HistoryPhoto({super.key, required this.url, required this.label});

  final String url;
  final String label;

  void _open(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text(label)),
          body: InteractiveViewer(
            maxScale: 5,
            child: Center(child: _PrivateImage(url: url)),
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
                child: _PrivateImage(
                  url: url,
                  query: 'thumb=100x100&',
                  fit: BoxFit.cover,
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

class _PrivateImage extends StatefulWidget {
  const _PrivateImage({required this.url, this.query = '', this.fit});

  final String url;
  final String query;
  final BoxFit? fit;

  @override
  State<_PrivateImage> createState() => _PrivateImageState();
}

class _PrivateImageState extends State<_PrivateImage> {
  late final Future<String> _token = PocketBaseService().fileToken();

  @override
  Widget build(BuildContext context) {
    final placeholder = ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
    );
    const broken = Center(child: Icon(Icons.broken_image_outlined));

    return FutureBuilder<String>(
      future: _token,
      builder: (context, snapshot) {
        if (snapshot.hasError) return broken;
        final token = snapshot.data;
        if (token == null) return placeholder;
        return Image.network(
          '${widget.url}?${widget.query}token=$token',
          fit: widget.fit,
          errorBuilder: (_, _, _) => broken,
        );
      },
    );
  }
}

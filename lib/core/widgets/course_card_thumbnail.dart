import 'package:flutter/material.dart';

/// Course photo that fills a dark course card, shaded so white text stays
/// readable. Shows nothing while loading or when the photo is missing, so the
/// card keeps its own background color.
class CourseCardThumbnail extends StatefulWidget {
  const CourseCardThumbnail({required this.url, super.key});

  final String url;

  @override
  State<CourseCardThumbnail> createState() => _CourseCardThumbnailState();
}

class _CourseCardThumbnailState extends State<CourseCardThumbnail> {
  late String _url = widget.url;
  bool _hasFailed = false;

  @override
  void didUpdateWidget(CourseCardThumbnail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.url == oldWidget.url) return;

    // The server signs a new link on every refresh. The same photo is kept
    // until its link stops working, so it is not downloaded again and again.
    if (_hasFailed || !_isSamePhoto(widget.url, _url)) {
      _url = widget.url;
      _hasFailed = false;
    }
  }

  static bool _isSamePhoto(String first, String second) =>
      first.split('?').first == second.split('?').first;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final int cacheWidth =
            (constraints.maxWidth * MediaQuery.devicePixelRatioOf(context))
                .round();

        return Image.network(
          _url,
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.cover,
          cacheWidth: cacheWidth > 0 ? cacheWidth : null,
          excludeFromSemantics: true,
          frameBuilder: (_, Widget child, int? frame, _) {
            if (frame == null) return const SizedBox.shrink();
            return DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    Color(0xA6000000),
                    Color(0x59000000),
                    Color(0x99000000),
                  ],
                ),
              ),
              child: child,
            );
          },
          errorBuilder: (_, _, _) {
            _hasFailed = true;
            return const SizedBox.shrink();
          },
        );
      },
    );
  }
}

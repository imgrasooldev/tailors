import 'package:flutter_svg/flutter_svg.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';

/// One drawing to show: its asset path, a name and what its numbers mean.
class ArtImage {
  const new(this.asset, {this.title = '', this.caption = ''});

  final String asset;
  final String title;
  final String caption;
}

/// Drawings are dark ink on white, like plates in a pattern book, so the
/// plate stays white in dark mode too.
const plateColor = Color(0xFFFFFFFF);
const _plateBorder = Color(0x1F1F3A5F);
const _ink = Color(0xFF1F3A5F);

/// The bare SVG with a soft placeholder while it loads.
class ArtSvg extends StatelessWidget {
  const new(this.asset, {this.fit = BoxFit.contain, super.key});

  final String asset;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    asset,
    fit: fit,
    placeholderBuilder: (_) => const Center(
      child: Icon(Icons.draw_outlined, color: Color(0x331F3A5F), size: 32),
    ),
    semanticsLabel: '',
    excludeFromSemantics: true,
  );
}

/// A drawing on a white rounded plate, with an optional caption under it.
/// Tapping opens [ArtViewer] at [index] of [gallery] (defaults to itself).
class ArtPlate extends StatelessWidget {
  const new({
    required this.image,
    this.gallery,
    this.index = 0,
    this.aspectRatio = 4 / 5,
    this.padding = Space.sm,
    this.showCaption = true,
    this.zoomable = true,
    this.radius = Corners.md,
    super.key,
  });

  final ArtImage image;
  final List<ArtImage>? gallery;
  final int index;
  final double aspectRatio;
  final double padding;
  final bool showCaption;
  final bool zoomable;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final plate = AspectRatio(
      aspectRatio: aspectRatio,
      child: Material(
        color: plateColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: const BorderSide(color: _plateBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: zoomable
              ? () => ArtViewer.open(
                  context,
                  gallery ?? [image],
                  initial: gallery == null ? 0 : index,
                )
              : null,
          child: Stack(
            children: [
              Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.all(padding),
                  child: ArtSvg(image.asset),
                ),
              ),
              if (zoomable)
                const PositionedDirectional(
                  end: 6,
                  bottom: 6,
                  child: Icon(
                    Icons.zoom_in,
                    size: 18,
                    color: Color(0x661F3A5F),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (!showCaption || image.caption.isEmpty) return plate;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        plate,
        const SizedBox(height: Space.xs),
        Text(
          image.caption,
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
            height: 1.45,
          ),
        ),
      ],
    );
  }
}

/// Full-screen, pinch-to-zoom drawings; swipe between the [images] of one
/// lesson or dictionary group.
///
/// [present] is the "show to customer" mode: no chrome but the name, large
/// and centred, so a customer can pick a neckline, collar or sleeve.
class ArtViewer extends StatefulWidget {
  const new({
    required this.images,
    this.initial = 0,
    this.present = false,
    super.key,
  });

  final List<ArtImage> images;
  final int initial;
  final bool present;

  static Future<void> open(
    BuildContext context,
    List<ArtImage> images, {
    int initial = 0,
    bool present = false,
  }) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) =>
          ArtViewer(images: images, initial: initial, present: present),
    ),
  );

  @override
  State<ArtViewer> createState() => _ArtViewerState();
}

class _ArtViewerState extends State<ArtViewer> {
  late final PageController _pages = PageController(
    initialPage: widget.initial.clamp(0, widget.images.length - 1),
  );
  late int _index = widget.initial.clamp(0, widget.images.length - 1);

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.images;
    final current = images[_index];
    final many = images.length > 1;
    final text = context.text;
    return Theme(
      data: Theme.of(context).copyWith(
        colorScheme: Theme.of(context).colorScheme
            .copyWith(surface: plateColor, onSurface: _ink),
      ),
      child: Scaffold(
        key: const Key('art-viewer'),
        backgroundColor: plateColor,
        appBar: AppBar(
          backgroundColor: plateColor,
          foregroundColor: _ink,
          leading: IconButton(
            key: const Key('art-viewer-close'),
            icon: const Icon(Icons.close),
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: widget.present || current.title.isEmpty
              ? null
              : Text(current.title, style: const TextStyle(color: _ink)),
          actions: [
            if (many)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: Space.md),
                child: Center(
                  child: Text(
                    context.l10n.guideArtCounter(_index + 1, images.length),
                    style: text.labelLarge?.copyWith(color: _ink),
                  ),
                ),
              ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _pages,
                  itemCount: images.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (context, i) => InteractiveViewer(
                    maxScale: 6,
                    child: Padding(
                      padding: const EdgeInsets.all(Space.md),
                      child: ArtSvg(images[i].asset),
                    ),
                  ),
                ),
              ),
              if (widget.present) ...[
                if (current.title.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      Space.md,
                      0,
                      Space.md,
                      Space.sm,
                    ),
                    child: Text(
                      current.title,
                      key: const Key('art-viewer-present-name'),
                      textAlign: TextAlign.center,
                      style: text.headlineMedium?.copyWith(
                        color: _ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
              ] else if (current.caption.isNotEmpty)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(
                    Space.md,
                    0,
                    Space.md,
                    Space.sm,
                  ),
                  padding: const EdgeInsets.all(Space.md),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F5F9),
                    borderRadius: BorderRadius.circular(Corners.md),
                  ),
                  constraints: const BoxConstraints(maxHeight: 180),
                  child: SingleChildScrollView(
                    child: Text(
                      current.caption,
                      style: text.bodyMedium?.copyWith(
                        color: _ink,
                        height: 1.5,
                      ),
                    ),
                  ),
                ),
              if (many)
                Padding(
                  padding: const EdgeInsets.only(bottom: Space.md),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left),
                        color: _ink,
                        onPressed: _index == 0
                            ? null
                            : () => _pages.previousPage(
                                duration: const Duration(milliseconds: 250),
                                curve: Curves.easeOut,
                              ),
                      ),
                      for (
                        var i = 0;
                        i < images.length && images.length <= 12;
                        i++
                      )
                        Container(
                          width: i == _index ? 18 : 7,
                          height: 7,
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          decoration: BoxDecoration(
                            color: i == _index
                                ? _ink
                                : _ink.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      IconButton(
                        icon: const Icon(Icons.chevron_right),
                        color: _ink,
                        onPressed: _index == images.length - 1
                            ? null
                            : () => _pages.nextPage(
                                duration: const Duration(milliseconds: 250),
                                curve: Curves.easeOut,
                              ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../models/section.dart';
import '../models/ticketcher_decoration.dart';
import '../models/ticket_radius.dart';
import '../models/ticket_watermark.dart';
import '../painters/vticketcher_painter.dart';
import '../painters/image_resolver.dart';
import 'blur_wrapper.dart';
import 'ticket_clipper.dart';
import 'ticket_guilloche_layer.dart';
import 'ticket_stamp_layer.dart';

/// A widget that creates a vertical ticket with customizable sections, borders, and dividers.
///
/// The [VTicketcher] widget is used to create vertical tickets with multiple sections,
/// each separated by notches and optional dividers. It supports various border styles,
/// corner rounding, and divider patterns.
///
/// Example:
/// ```dart
/// VTicketcher(
///   sections: [
///     Section(
///       child: Text('Header Section'),
///       padding: EdgeInsets.all(16),
///     ),
///     Section(
///       child: Text('Content Section'),
///       padding: EdgeInsets.all(16),
///     ),
///   ],
///   notchRadius: 10.0,
///   width: 300,
///   decoration: TicketcherDecoration(
///     borderRadius: TicketRadius.all(8.0),
///     backgroundColor: Colors.white,
///     border: Border.all(color: Colors.grey),
///     divider: TicketDivider.dotted(
///       color: Colors.grey,
///       thickness: 1.0,
///       dotSize: 4.0,
///       dotSpacing: 8.0,
///     ),
///   ),
/// )
/// ```
class VTicketcher extends StatefulWidget {
  /// The list of sections to be displayed in the ticket.
  ///
  /// Each section represents a distinct part of the ticket with its own content
  /// and padding. The sections are stacked vertically in the order they appear
  /// in this list.
  final List<Section> sections;

  /// The radius of the notches between ticket sections.
  ///
  /// This determines how rounded the cutouts between sections will be.
  /// Defaults to 10.0.
  final double notchRadius;

  /// The width of the ticket.
  ///
  /// If null, the ticket will expand to fill the available width.
  final double? width;

  /// The decoration properties for the ticket.
  ///
  /// This includes properties like border radius, background color,
  /// border style, and divider style.
  final TicketcherDecoration decoration;
  final VoidCallback? onTap;

  /// Creates a new [VTicketcher].
  ///
  /// The [sections] parameter must contain at least 2 sections.
  /// The [notchRadius] defaults to 10.0.
  /// The [width] is optional and defaults to null.
  /// The [decoration] defaults to a basic [TicketcherDecoration].
  // Not `const`: the bottomBorderStyle/borderRadius invariant assert below
  // accesses fields on the `decoration` parameter, which Dart's const-evaluator
  // rejects for const constructors. The runtime assert remains.
  VTicketcher({
    super.key,
    required this.sections,
    this.notchRadius = 10.0,
    this.width,
    this.decoration = const TicketcherDecoration(),
    this.onTap,
  }) : assert(
         sections.length >= 2,
         'VTicketcher must have at least 2 sections',
       ) {
    assert(
      decoration.bottomBorderStyle == null ||
          (decoration.borderRadius.corner != TicketCorner.bottom &&
              decoration.borderRadius.corner != TicketCorner.bottomLeft &&
              decoration.borderRadius.corner != TicketCorner.bottomRight &&
              decoration.borderRadius.corner != TicketCorner.all),
      'Cannot use bottomBorderStyle when there is a bottom border radius',
    );
    assert(
      decoration.topBorderStyle == null ||
          (decoration.borderRadius.corner != TicketCorner.top &&
              decoration.borderRadius.corner != TicketCorner.topLeft &&
              decoration.borderRadius.corner != TicketCorner.topRight &&
              decoration.borderRadius.corner != TicketCorner.all),
      'Cannot use topBorderStyle when there is a top border radius',
    );
  }

  @override
  State<VTicketcher> createState() => _VTicketcherState();
}

/// The state for the [VTicketcher] widget.
///
/// This state class manages the height calculations for each section
/// and handles the layout of the ticket sections.
class _VTicketcherState extends State<VTicketcher> {
  /// Keys used to measure the height of each section.
  final List<GlobalKey> _sectionKeys = [];

  /// The calculated heights of each section.
  final List<double> _sectionHeights = [];

  /// Image resolver for loading and caching images
  final ImageResolver _imageResolver = ImageResolver();

  /// Resolved decoration background image
  ui.Image? _decorationBackgroundImage;

  /// Resolved section background images
  final Map<int, ui.Image> _sectionBackgroundImages = {};

  @override
  void initState() {
    super.initState();
    // Initialize keys and heights for each section
    _sectionKeys.addAll(
      List.generate(widget.sections.length, (index) => GlobalKey()),
    );
    _sectionHeights.addAll(List.filled(widget.sections.length, 0));

    // Load images and calculate section heights after the first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Load images
      _loadImages();

      // Calculate section heights
      for (int i = 0; i < _sectionKeys.length; i++) {
        if (_sectionKeys[i].currentContext != null) {
          final RenderBox renderBox =
              _sectionKeys[i].currentContext!.findRenderObject() as RenderBox;
          setState(() {
            _sectionHeights[i] = renderBox.size.height;
          });
        }
      }
    });
  }

  @override
  void didUpdateWidget(VTicketcher oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Handle section count changes
    if (oldWidget.sections.length != widget.sections.length) {
      _updateSectionKeysAndHeights();
    }

    // Reload images if they changed
    bool needsReload = false;

    if (oldWidget.decoration.backgroundImage !=
        widget.decoration.backgroundImage) {
      needsReload = true;
    }

    if (oldWidget.sections.length != widget.sections.length) {
      needsReload = true;
    } else {
      for (int i = 0; i < widget.sections.length; i++) {
        if (oldWidget.sections[i].backgroundImage !=
            widget.sections[i].backgroundImage) {
          needsReload = true;
          break;
        }
      }
    }

    if (needsReload) {
      _loadImages();
    }
  }

  /// Updates section keys and heights when section count changes.
  void _updateSectionKeysAndHeights() {
    final newCount = widget.sections.length;
    final oldCount = _sectionKeys.length;

    if (newCount > oldCount) {
      // Add new keys and heights
      for (int i = oldCount; i < newCount; i++) {
        _sectionKeys.add(GlobalKey());
        _sectionHeights.add(0);
      }
    } else if (newCount < oldCount) {
      // Remove excess keys and heights
      _sectionKeys.removeRange(newCount, oldCount);
      _sectionHeights.removeRange(newCount, oldCount);
    }

    // Recalculate heights after build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (int i = 0; i < _sectionKeys.length; i++) {
        if (_sectionKeys[i].currentContext != null) {
          final RenderBox renderBox =
              _sectionKeys[i].currentContext!.findRenderObject() as RenderBox;
          if (mounted) {
            setState(() {
              _sectionHeights[i] = renderBox.size.height;
            });
          }
        }
      }
    });
  }

  @override
  void dispose() {
    _imageResolver.dispose();
    super.dispose();
  }

  /// Loads all images (decoration and section backgrounds)
  Future<void> _loadImages() async {
    // Load decoration background image
    if (widget.decoration.backgroundImage != null) {
      final image = await _imageResolver.resolveImage(
        widget.decoration.backgroundImage!,
        configuration: ImageConfiguration.empty,
      );
      if (mounted) {
        setState(() {
          _decorationBackgroundImage = image;
        });
      }
    } else if (mounted && _decorationBackgroundImage != null) {
      setState(() {
        _decorationBackgroundImage = null;
      });
    }

    // Load section background images
    _sectionBackgroundImages.clear();
    for (int i = 0; i < widget.sections.length; i++) {
      final section = widget.sections[i];
      if (section.backgroundImage != null) {
        final image = await _imageResolver.resolveImage(
          section.backgroundImage!,
          configuration: ImageConfiguration.empty,
        );
        if (mounted && image != null) {
          setState(() {
            _sectionBackgroundImages[i] = image;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: SizedBox(
        width: widget.width,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final ticketWidget = BlurWrapper(
              blurEffect: widget.decoration.blurEffect,
              notchRadius: widget.notchRadius,
              decoration: widget.decoration,
              sectionMeasurements: _sectionHeights,
              isVertical: true,
              child: IntrinsicHeight(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: VTicketcherPainter(
                      notchRadius: widget.notchRadius,
                      decoration: widget.decoration,
                      sectionHeights: _sectionHeights,
                      sections: widget.sections,
                      decorationBackgroundImage: _decorationBackgroundImage,
                      sectionBackgroundImages: _sectionBackgroundImages,
                    ),
                    child: _withBackgroundLayers(
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(widget.sections.length, (
                          index,
                        ) {
                          final section = widget.sections[index];
                          return GestureDetector(
                            onTap: section.onTap,
                            child: Container(
                              key: _sectionKeys[index],
                              padding: section.padding,
                              child: section.child,
                            ),
                          );
                        }),
                      ),
                    ),
                  ),
                ),
              ),
            );

            return wrapTicketStatusAndStamp(
              ticket: ticketWidget,
              decoration: widget.decoration,
              clipper: VTicketcherClipper(
                notchRadius: widget.notchRadius,
                decoration: widget.decoration,
                sectionHeights: _sectionHeights,
              ),
            );
          },
        ),
      ),
    );
  }

  /// Wraps the section [content] with the background layers that sit
  /// behind it and are clipped to the ticket shape: the guilloché lines,
  /// then a widget watermark (mirroring how text watermarks are painted).
  /// Returns [content] unchanged when there are none.
  Widget _withBackgroundLayers(Widget content) {
    final watermark = widget.decoration.watermark;
    final guilloche = widget.decoration.guilloche;
    final hasWidgetWatermark =
        watermark?.type == WatermarkType.widget && watermark?.widget != null;

    if (!hasWidgetWatermark && guilloche == null) {
      return content;
    }

    final clipper = VTicketcherClipper(
      notchRadius: widget.notchRadius,
      decoration: widget.decoration,
      sectionHeights: _sectionHeights,
    );
    return Stack(
      children: [
        if (guilloche != null)
          Positioned.fill(
            child: buildGuillocheLayer(guilloche: guilloche, clipper: clipper),
          ),
        if (hasWidgetWatermark)
          Positioned.fill(
            child: ClipPath(
              clipper: clipper,
              child: _buildWidgetWatermark(watermark!),
            ),
          ),
        content,
      ],
    );
  }

  /// Builds the styled, aligned widget watermark (size, opacity, rotation,
  /// offset, alignment). Positioning and clipping are handled by the caller.
  ///
  /// Note: Widget watermarks do not support repeat functionality.
  /// Only text watermarks support repeating patterns.
  Widget _buildWidgetWatermark(TicketWatermark watermark) {
    Widget watermarkWidget = watermark.widget!;

    // Apply size constraints if specified
    if (watermark.width != null || watermark.height != null) {
      watermarkWidget = SizedBox(
        width: watermark.width,
        height: watermark.height,
        child: watermarkWidget,
      );
    }

    // Apply opacity
    watermarkWidget = Opacity(
      opacity: watermark.opacity,
      child: watermarkWidget,
    );

    // Apply rotation if specified
    if (watermark.rotation != 0) {
      watermarkWidget = Transform.rotate(
        angle: watermark.rotation * math.pi / 180, // Convert degrees to radians
        child: watermarkWidget,
      );
    }

    // Apply offset
    if (watermark.offset != Offset.zero) {
      watermarkWidget = Transform.translate(
        offset: watermark.offset,
        child: watermarkWidget,
      );
    }

    // Align within the (clipped) full-ticket bounds.
    return Align(alignment: watermark.flutterAlignment, child: watermarkWidget);
  }
}

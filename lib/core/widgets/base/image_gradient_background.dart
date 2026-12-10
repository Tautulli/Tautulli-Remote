import 'dart:async';
import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/widgets.dart';
import 'package:palette_generator_master/palette_generator_master.dart';

// =============================================================================
// ImageGradientBackground
// =============================================================================
// Disclosure: Produced with heavy involvement from Claude Code.
//
// OVERVIEW
// --------
// Produces an image-derived gradient background. The image is divided into a
// 3x3 grid of nine regions. The most prominent color from each region becomes
// the color anchor for that cell. The center row may use the most vivid color
// instead when the top and bottom rows are both dark. A fragment shader blends
// the nine anchors smoothly, darkens them, and dithers the result.
//
// DATA FLOW
// ---------
// 1. _extractColors     Entry point. Returns cached result immediately, or
//                       delegates to _fetch (deduplicating concurrent calls
//                       for the same URI via _pendingRequests).
//
// 2. _resolveImageSize  Resolves pixel dimensions via the ImageProvider stream.
//                       Must complete before palette calls because
//                       Rect.fromLTWH requires absolute pixel coordinates.
//
// 3. _fetch             Fires 9 parallel PaletteGeneratorMaster calls, one per
//                       grid region in row-major order (TL, TC, TR, CL, CC, CR,
//                       BL, BC, BR). All calls use ColorSpace.lab (perceptually
//                       uniform) and filters: const [] (bypasses the default
//                       exclusion filter so blacks/whites/grays are included).
//                       Average lightness is computed by folding across all nine
//                       region palettes combined, which tile the whole image and
//                       avoid the need for a separate full-image palette call.
//
// 4. Color selection    Per-region colors are selected in two passes:
//
//                       Pass 1 - Top and bottom rows are processed first using
//                       _colorFromPalette, which picks the most-populous color
//                       that passes the usability test (_isUsableColor).
//
//                       Pass 2 - If both the top AND bottom row averages fall
//                       below _surroundingDarkThreshold, the center row switches
//                       to _lighterColorFromPalette, which scores candidates by
//                       lightness x saturation instead of population. This
//                       creates visual separation when the surrounding rows are
//                       dark.
//
// 5. Brightness boost   If the whole-image average lightness is >= _lightThreshold
//                       (i.e. the poster is light-toned), each selected color has
//                       its HSL lightness raised by _lightBoost, clamped to
//                       _maxBoostedLightness. Dark and mid-range posters are left
//                       unchanged.
//
// 6. Caching            The resulting list of 9 Colors is stored in _colorCache
//                       keyed by URI string. The cache persists for the app
//                       session.
//
// RENDERING PIPELINE
// ------------------
// AnimatedOpacity       Wraps the visual layer. Uses a ValueKey(cacheKey) so
//                       changing the URI destroys the widget immediately (no
//                       fade-out of the old gradient). Fades in over 400ms once
//                       both the colors and the shader are available.
//
// CustomPaint           Draws one rect with the shaders/image_gradient.frag
//   (_GradientPainter)  fragment shader. Until the colors and the shader are
//                       both available, painter is null and nothing is drawn.
//
// FRAGMENT SHADER
// ---------------
// Each anchor first moves halfway toward the average of its column, which
// softens the contrast between the top, center and bottom rows.
//
// For each pixel the shader blends the nine anchors in two passes: along each
// row by x, then between the three row results by y. Each pass eases between
// neighboring anchors with smoothstep, so the slope stays continuous across
// cell edges and no blur is needed to hide creases.
//
// Near the canvas edges the gradient fades out over the same distance a
// Gaussian blur of sigma 25 would fade it. The 40% black that darkens the
// gradient for text contrast covers the faded edges too. Last, the shader adds
// +/-1 level of triangular dither so the 8-bit output doesn't band.
//
// The anchors sit at 0, 0.5 and 1 of the width. Down the height, the top and
// middle rows sit at 0 and 0.5 of meshHeight (the full height by default),
// and the bottom row sits at the bottom of the canvas.
//
// =============================================================================

// ─── Tuning ───────────────────────────────────────────────────────────────────

/// Color used when a region produces no usable saturated color.
const _fallbackColor = Color(0xFF1C1C1E);

/// Whole-image average lightness at or above which a brightness boost is applied.
/// Below this value (dark and mid-range posters) colors keep their natural lightness.
const _lightThreshold = 0.60;

/// How much lightness is added to each color when the image exceeds [_lightThreshold].
const _lightBoost = 0.40;

/// Upper bound on lightness after boosting, preventing colors from washing out to near-white.
const _maxBoostedLightness = 0.80;

/// Average lightness of the top row AND bottom row below which the center row is
/// re-selected to prefer the brightest available saturated color rather than the
/// most-populous one, creating visual separation between the rows.
const _surroundingDarkThreshold = 0.35;

// ─── Cache ───────────────────────────────────────────────────────────────────

final Map<String, List<Color>> _colorCache = {};

// Deduplicates concurrent extraction requests for the same URI so only one
// network fetch and palette calculation runs at a time per image.
final Map<String, Future<List<Color>?>> _pendingRequests = {};

FragmentProgram? _program;

final Future<FragmentProgram?> _programFuture = FragmentProgram.fromAsset(
  'shaders/image_gradient.frag',
).then<FragmentProgram?>((program) => _program = program, onError: (_) => null);

// ─── Widget ───────────────────────────────────────────────────────────────────

/// Splits the poster into nine regions (3 columns x 3 rows), picks the most
/// prominent saturated color from each, and maps them to a smooth gradient drawn
/// by a fragment shader.
class ImageGradientBackground extends StatefulWidget {
  final Uri? imageUri;
  final Map<String, String> httpHeaders;

  /// Height the top and middle anchor rows are placed against; the bottom row stays at the bottom. Defaults to the full
  /// height.
  final double? meshHeight;

  const ImageGradientBackground({
    super.key,
    required this.imageUri,
    this.httpHeaders = const {},
    this.meshHeight,
  });

  @override
  State<ImageGradientBackground> createState() => _ImageGradientBackgroundState();
}

class _ImageGradientBackgroundState extends State<ImageGradientBackground> {
  late Future<List<Color>?> _colorsFuture;

  @override
  void initState() {
    super.initState();
    _colorsFuture = _load(widget.imageUri, widget.httpHeaders);
  }

  @override
  void didUpdateWidget(ImageGradientBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageUri != widget.imageUri) {
      _colorsFuture = _load(widget.imageUri, widget.httpHeaders);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cacheKey = widget.imageUri?.toString() ?? '';

    return FutureBuilder<List<Color>?>(
      future: _colorsFuture,
      builder: (context, snapshot) {
        final colors = _colorCache[cacheKey] ?? snapshot.data;
        final program = _program;
        final ready = colors != null && program != null;

        return AnimatedOpacity(
          key: ValueKey(cacheKey),
          duration: const Duration(milliseconds: 400),
          opacity: ready ? 1.0 : 0.0,
          child: CustomPaint(
            painter: ready
                ? _GradientPainter(
                    program: program,
                    colors: colors,
                    meshHeight: widget.meshHeight,
                  )
                : null,
          ),
        );
      },
    );
  }
}

// Extracts the colors while the shader loads, so the gradient appears once both are ready.
Future<List<Color>?> _load(Uri? uri, Map<String, String> headers) async {
  final colors = _extractColors(uri, headers);
  await _programFuture;
  return colors;
}

// ─── Color extraction ─────────────────────────────────────────────────────────

Future<List<Color>?> _extractColors(Uri? uri, Map<String, String> headers) {
  if (uri == null) return Future.value(null);
  final cacheKey = uri.toString();
  final cached = _colorCache[cacheKey];
  if (cached != null) return Future.value(cached);
  return _pendingRequests[cacheKey] ??= _fetch(cacheKey, headers);
}

Future<List<Color>?> _fetch(String cacheKey, Map<String, String> headers) async {
  try {
    final provider = CachedNetworkImageProvider(cacheKey, headers: headers);

    // Region rects need absolute pixel dimensions before palette calls can be made.
    final imageSize = await _resolveImageSize(provider);
    final imageWidth = imageSize.width;
    final imageHeight = imageSize.height;

    // 9 parallel palette calls, one per grid region in row-major order (TL to BR).
    // filters: const [] bypasses the default exclusion filter so whites, blacks, and
    // grays are included, ensuring average lightness reflects the true brightness of
    // the poster rather than just its saturated mid-tones.
    final palettes = await Future.wait([
      for (int gridRow = 0; gridRow < 3; gridRow++)
        for (int gridCol = 0; gridCol < 3; gridCol++)
          PaletteGeneratorMaster.fromImageProvider(
            provider,
            region: Rect.fromLTWH(
              gridCol * imageWidth / 3,
              gridRow * imageHeight / 3,
              imageWidth / 3,
              imageHeight / 3,
            ),
            colorSpace: ColorSpace.lab,
            filters: const [],
          ),
    ]);

    // Population-weighted average lightness across all nine regions combined.
    // The regions tile the whole image, so this is equivalent to a whole-image average.
    final allRegionColors = [for (final palette in palettes) ...palette.paletteColors];
    final totalPopulation = allRegionColors.fold<int>(0, (sum, c) => sum + c.population);
    final avgLightness = totalPopulation > 0
        ? allRegionColors.fold<double>(
                0.0,
                (sum, c) => sum + HSLColor.fromColor(c.color).lightness * c.population,
              ) /
              totalPopulation
        : 0.5;

    // Build top and bottom rows first; their average lightness decides the center strategy.
    final topRowColors = [
      _colorFromPalette(palettes[0], avgLightness),
      _colorFromPalette(palettes[1], avgLightness),
      _colorFromPalette(palettes[2], avgLightness),
    ];
    final bottomRowColors = [
      _colorFromPalette(palettes[6], avgLightness),
      _colorFromPalette(palettes[7], avgLightness),
      _colorFromPalette(palettes[8], avgLightness),
    ];

    final topRowAvgLightness = _rowLightnessAvg(topRowColors);
    final bottomRowAvgLightness = _rowLightnessAvg(bottomRowColors);
    final shouldOverrideCenterRow =
        topRowAvgLightness < _surroundingDarkThreshold && bottomRowAvgLightness < _surroundingDarkThreshold;

    final centerRowColors = shouldOverrideCenterRow
        ? [
            _lighterColorFromPalette(palettes[3], avgLightness),
            _lighterColorFromPalette(palettes[4], avgLightness),
            _lighterColorFromPalette(palettes[5], avgLightness),
          ]
        : [
            _colorFromPalette(palettes[3], avgLightness),
            _colorFromPalette(palettes[4], avgLightness),
            _colorFromPalette(palettes[5], avgLightness),
          ];

    final colors = [...topRowColors, ...centerRowColors, ...bottomRowColors];

    _colorCache[cacheKey] = colors;
    return colors;
  } catch (_) {
    return null;
  } finally {
    _pendingRequests.remove(cacheKey);
  }
}

// Resolves the pixel dimensions of [provider] by attaching a one-shot stream
// listener. The ImageProvider API does not expose dimensions directly, so this
// is the only way to obtain them before the image is rendered.
Future<Size> _resolveImageSize(ImageProvider provider) {
  final completer = Completer<Size>();
  final stream = provider.resolve(const ImageConfiguration());
  late final ImageStreamListener listener;
  listener = ImageStreamListener(
    (imageInfo, _) {
      completer.complete(Size(imageInfo.image.width.toDouble(), imageInfo.image.height.toDouble()));
      stream.removeListener(listener);
    },
    onError: (exception, stackTrace) {
      completer.completeError(exception, stackTrace);
      stream.removeListener(listener);
    },
  );
  stream.addListener(listener);
  return completer.future;
}

// ─── Color selection ─────────────────────────────────────────────────────────

// Returns true for colors that make viable gradient anchors. Near-black (L < 0.05),
// near-white (L > 0.95), and near-gray (S < 0.05) are excluded because they produce
// visually flat or indistinct results.
bool _isUsableColor(HSLColor hslColor) =>
    hslColor.lightness > 0.05 && hslColor.lightness < 0.95 && hslColor.saturation > 0.05;

// Applies a brightness boost when the image average exceeds _lightThreshold.
// Returns [original] unchanged when no boost is needed.
Color _applyBoost(Color original, HSLColor hslColor, double avgLightness) {
  if (avgLightness >= _lightThreshold) {
    return hslColor.withLightness((hslColor.lightness + _lightBoost).clamp(0.0, _maxBoostedLightness)).toColor();
  }
  return original;
}

// Returns the most-populous usable color in the region, with boost applied if needed.
Color _colorFromPalette(PaletteGeneratorMaster palette, double avgLightness) {
  for (final paletteColor in palette.paletteColors) {
    final hslColor = HSLColor.fromColor(paletteColor.color);
    if (_isUsableColor(hslColor)) {
      return _applyBoost(paletteColor.color, hslColor, avgLightness);
    }
  }
  return _fallbackColor;
}

// Returns the average HSL lightness across the three colors in a row.
double _rowLightnessAvg(List<Color> row) =>
    (HSLColor.fromColor(row[0]).lightness +
        HSLColor.fromColor(row[1]).lightness +
        HSLColor.fromColor(row[2]).lightness) /
    3;

// Selects the color furthest from black by scoring lightness x saturation,
// rewarding vivid bright colors over pale washed-out ones or dark vivid ones.
// Used for the center row when surrounding rows are dark.
Color _lighterColorFromPalette(PaletteGeneratorMaster palette, double avgLightness) {
  Color? bestColor;
  HSLColor? bestHslColor;
  double bestColorScore = -1;

  for (final paletteColor in palette.paletteColors) {
    final hslColor = HSLColor.fromColor(paletteColor.color);
    if (_isUsableColor(hslColor)) {
      final colorScore = hslColor.lightness * hslColor.saturation;
      if (colorScore > bestColorScore) {
        bestColorScore = colorScore;
        bestColor = paletteColor.color;
        bestHslColor = hslColor;
      }
    }
  }

  if (bestColor == null) return _fallbackColor;
  return _applyBoost(bestColor, bestHslColor!, avgLightness);
}

// ─── Painter ──────────────────────────────────────────────────────────────────

// Fills the canvas with the image_gradient fragment shader. Uniform order must match the shader:
// size, meshHeight, then the nine anchor colors in row-major order (TL to BR).
class _GradientPainter extends CustomPainter {
  final FragmentProgram program;
  final List<Color> colors;
  final double? meshHeight;

  const _GradientPainter({
    required this.program,
    required this.colors,
    this.meshHeight,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final shader = program.fragmentShader()
      ..setFloat(0, size.width)
      ..setFloat(1, size.height)
      ..setFloat(2, meshHeight ?? size.height);
    var index = 3;
    for (final color in colors) {
      shader
        ..setFloat(index++, color.r)
        ..setFloat(index++, color.g)
        ..setFloat(index++, color.b);
    }

    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(covariant _GradientPainter old) =>
      program != old.program || colors != old.colors || meshHeight != old.meshHeight;
}

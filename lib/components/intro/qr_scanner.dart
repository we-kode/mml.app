import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/intro/viewfinder_painter.dart';
import 'package:mml_app/theme/wkd_space.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// Camera over the whole area with a viewfinder, which moves to a detected
/// code and frames it. Reports each scanned code once, after the viewfinder
/// has reached it.
class QrScanner extends StatefulWidget {
  /// Called with the first scan of each code.
  final ValueChanged<Barcode> onDetect;

  /// Initializes the scanner.
  const QrScanner({super.key, required this.onDetect});

  /// Returns the area on a [screen] filled with the camera picture of the
  /// size [image], which encloses the [corners] of a code in the picture with
  /// a margin, or null without corners. In [landscape] the picture is turned.
  @visibleForTesting
  static Rect? frameOnScreen(
    List<Offset> corners,
    Size image,
    Size screen, {
    bool landscape = false,
  }) {
    if (corners.isEmpty || image.isEmpty || screen.isEmpty) {
      return null;
    }

    final preview = landscape ? image.flipped : image;
    final ratio = ScanWindowUtils.calculateBoxFitRatio(
      boxFit: BoxFit.cover,
      cameraPreviewSize: preview,
      size: screen,
    );
    final offset = Offset(
      (preview.width * ratio.widthRatio - screen.width) / 2,
      (preview.height * ratio.heightRatio - screen.height) / 2,
    );
    final points = [
      for (final corner in corners)
        Offset(corner.dx * ratio.widthRatio, corner.dy * ratio.heightRatio) -
            offset,
    ];

    return Rect.fromLTRB(
      points.map((point) => point.dx).reduce(min),
      points.map((point) => point.dy).reduce(min),
      points.map((point) => point.dx).reduce(max),
      points.map((point) => point.dy).reduce(max),
    ).inflate(WkdSpace.s3);
  }

  @override
  State<QrScanner> createState() => _QrScannerState();
}

class _QrScannerState extends State<QrScanner> {
  /// Share of the shorter side the idle viewfinder takes.
  static const double _idleShare = 0.62;

  static const Duration _move = Duration(milliseconds: 250);

  static const Duration _lost = Duration(milliseconds: 700);

  final MobileScannerController _controller = MobileScannerController();

  final Set<String> _reported = {};

  Size _size = Size.zero;

  Rect? _code;

  Timer? _release;

  @override
  void dispose() {
    _release?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    final barcode = capture.barcodes.firstOrNull;
    if (barcode == null) {
      return;
    }

    _release?.cancel();
    _release = Timer(_lost, () {
      if (mounted) {
        setState(() => _code = null);
      }
    });
    setState(() => _code = _frameOf(barcode, capture.size));

    final value = barcode.rawValue;
    if (value == null || !_reported.add(value)) {
      return;
    }

    Future<void>.delayed(_move, () {
      if (mounted) {
        widget.onDetect(barcode);
      }
    });
  }

  Rect? _frameOf(Barcode barcode, Size image) {
    final orientation = _controller.value.deviceOrientation;
    return QrScanner.frameOnScreen(
      barcode.corners,
      image,
      _size,
      landscape:
          orientation == DeviceOrientation.landscapeLeft ||
          orientation == DeviceOrientation.landscapeRight,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        _size = constraints.biggest;
        final idle = Rect.fromCenter(
          center: _size.center(Offset.zero),
          width: _size.shortestSide * _idleShare,
          height: _size.shortestSide * _idleShare,
        );
        return Stack(
          fit: StackFit.expand,
          children: [
            MobileScanner(controller: _controller, onDetect: _onDetect),
            ExcludeSemantics(
              child: TweenAnimationBuilder<Rect?>(
                tween: RectTween(end: _code ?? idle),
                duration: _move,
                curve: Curves.easeOutCubic,
                builder: (context, frame, _) => CustomPaint(
                  painter: ViewfinderPainter(
                    frame: frame ?? idle,
                    color: colors.primary,
                    halo: colors.onPrimary,
                    width: WkdSpace.s1,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

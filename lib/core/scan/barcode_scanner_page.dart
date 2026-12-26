import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart' show Geolocator;
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../ui/ui.dart';

/// What a scan led to, shown under the camera.
typedef ScanResult = ({bool ok, String message});

/// Shows the camera's picture and reports each code it reads.
typedef ScanCamera = Widget Function(ValueChanged<String> onCode);

/// Full-screen barcode camera. It stays open for the next item until Done.
class BarcodeScannerPage extends StatefulWidget {
  const BarcodeScannerPage({required this.onCode, this.camera, super.key});

  final Future<ScanResult> Function(String code) onCode;

  /// Replaces the real camera in tests.
  @visibleForTesting
  final ScanCamera? camera;

  static Future<void> open(BuildContext context, Future<ScanResult> Function(String code) onCode) =>
      Navigator.of(context, rootNavigator: true).push<void>(MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => BarcodeScannerPage(onCode: onCode),
      ));

  /// Reads one code and closes. Null when the person leaves without scanning.
  static Future<String?> readOne(BuildContext context) => Navigator.of(context, rootNavigator: true).push<String>(
        MaterialPageRoute<String>(
          fullscreenDialog: true,
          builder: (BuildContext ctx) => BarcodeScannerPage(onCode: (String code) async {
            Navigator.of(ctx).pop(code);
            return (ok: true, message: code);
          }),
        ),
      );

  @override
  State<BarcodeScannerPage> createState() => _BarcodeScannerPageState();
}

class _BarcodeScannerPageState extends State<BarcodeScannerPage> {
  /// A barcode left in view is read many times a second. It counts again only
  /// after it has been out of view this long.
  static const Duration _gone = Duration(milliseconds: 1200);

  MobileScannerController? _controller;
  final Stopwatch _sinceSeen = Stopwatch();
  String? _last;
  bool _busy = false;
  ScanResult? _result;

  @override
  void initState() {
    super.initState();
    if (widget.camera == null) _controller = MobileScannerController();
  }

  @override
  void dispose() {
    unawaited(_controller?.dispose());
    super.dispose();
  }

  Future<void> _read(String code) async {
    final bool same = code == _last && _sinceSeen.elapsed < _gone;
    if (_busy) return;
    _sinceSeen
      ..reset()
      ..start();
    if (same) return;
    _last = code;
    _busy = true;
    unawaited(HapticFeedback.mediumImpact());
    final ScanResult r = await widget.onCode(code);
    _busy = false;
    // Choosing a size can take a while: the same item is still in front.
    _sinceSeen.reset();
    if (mounted) setState(() => _result = r);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final ScanResult? r = _result;
    return Scaffold(
      appBar: RqAppBar(
        title: l.scanTitle,
        actions: <Widget>[
          if (_controller case final MobileScannerController c)
            RqIconChip(tooltip: l.scanLight, onTap: c.toggleTorch, child: const Icon(Icons.flashlight_on_outlined)),
        ],
      ),
      bottomNavigationBar: RqActionBar(
        primary: RqButton.primary(label: l.scanDone, onPressed: () => Navigator.of(context).pop()),
      ),
      body: Column(children: <Widget>[
        Expanded(child: widget.camera?.call(_read) ?? _Camera(controller: _controller!, onCode: _read)),
        Padding(
          padding: AppSpacing.page,
          child: Semantics(
            liveRegion: true,
            child: Row(children: <Widget>[
              RqIconTile(
                icon: r == null
                    ? Icons.qr_code_scanner_rounded
                    : r.ok
                        ? Icons.check_rounded
                        : Icons.error_outline_rounded,
                color: r == null
                    ? AppColors.brandBlue
                    : r.ok
                        ? AppColors.positive
                        : AppColors.warning,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: Text(r?.message ?? l.scanHint, style: AppTextStyles.bodyStrong)),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _Camera extends StatelessWidget {
  const _Camera({required this.controller, required this.onCode});
  final MobileScannerController controller;
  final ValueChanged<String> onCode;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return MobileScanner(
      controller: controller,
      onDetect: (BarcodeCapture capture) {
        final String? code = capture.barcodes.firstOrNull?.rawValue;
        if (code != null && code.isNotEmpty) onCode(code);
      },
      errorBuilder: (_, MobileScannerException e) => ColoredBox(
        color: RqSky.pageColor(context),
        child: e.errorCode == MobileScannerErrorCode.permissionDenied
            ? RqErrorState(
                icon: Icons.no_photography_outlined,
                title: l.scanNoAccess,
                message: l.scanNoAccessBody,
                retryLabel: l.scanOpenSettings,
                onRetry: Geolocator.openAppSettings,
              )
            : RqErrorState(icon: Icons.no_photography_outlined, title: l.scanNoCamera, message: l.scanNoCameraBody),
      ),
    );
  }
}

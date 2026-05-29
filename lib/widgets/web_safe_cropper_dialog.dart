// ignore_for_file: implementation_imports

import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart'
    show RotationAngle, WebThemeData, WebTranslations;
import 'package:image_cropper_for_web/src/cropper_dialog.dart';

class WebSafeCropperDialog extends StatefulWidget {
  const WebSafeCropperDialog({
    super.key,
    required this.cropper,
    required this.initCropper,
    required this.crop,
    required this.rotate,
    required this.scale,
    required this.cropperContainerWidth,
    required this.cropperContainerHeight,
    required this.translations,
    this.themeData,
  });

  final Widget cropper;
  final void Function() initCropper;
  final Future<String?> Function() crop;
  final void Function(RotationAngle) rotate;
  final void Function(num) scale;
  final double cropperContainerWidth;
  final double cropperContainerHeight;
  final WebTranslations translations;
  final WebThemeData? themeData;

  @override
  State<WebSafeCropperDialog> createState() => _WebSafeCropperDialogState();
}

class _WebSafeCropperDialogState extends State<WebSafeCropperDialog> {
  static const _readyAfter = Duration(milliseconds: 450);
  var _ready = false;

  @override
  void initState() {
    super.initState();
    Future<void>(() async {
      await Future<void>.delayed(_readyAfter);
      if (mounted) setState(() => _ready = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        AbsorbPointer(
          absorbing: !_ready,
          child: CropperDialog(
            cropper: widget.cropper,
            initCropper: widget.initCropper,
            crop: widget.crop,
            rotate: widget.rotate,
            scale: widget.scale,
            cropperContainerWidth: widget.cropperContainerWidth,
            cropperContainerHeight: widget.cropperContainerHeight,
            translations: widget.translations,
            themeData: widget.themeData,
          ),
        ),
        if (!_ready)
          Positioned.fill(
            child: Material(
              color: Colors.white.withValues(alpha: 0.85),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: theme.colorScheme.primary),
                    const SizedBox(height: 16),
                    Text(
                      'Preparing crop…',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

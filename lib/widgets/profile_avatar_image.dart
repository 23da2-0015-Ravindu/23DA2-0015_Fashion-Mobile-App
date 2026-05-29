import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:flutter/material.dart';

class ProfileAvatarImage extends StatefulWidget {
  const ProfileAvatarImage({
    super.key,
    required this.url,
    required this.size,
    required this.accentColor,
  });

  final String url;
  final double size;
  final Color accentColor;

  @override
  State<ProfileAvatarImage> createState() => _ProfileAvatarImageState();
}

class _ProfileAvatarImageState extends State<ProfileAvatarImage> {
  static const int _maxBytes = 10 * 1024 * 1024;

  Future<Uint8List?>? _webLoadFuture;

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      _scheduleWebLoad(widget.url);
    }
  }

  @override
  void didUpdateWidget(ProfileAvatarImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (kIsWeb && oldWidget.url != widget.url) {
      _scheduleWebLoad(widget.url);
    }
  }

  void _scheduleWebLoad(String url) {
    debugPrint(
      '[ProfilePhoto][UI] ProfileAvatarImage web: Storage.getData url=$url',
    );
    _webLoadFuture =
        FirebaseStorage.instance.refFromURL(url).getData(_maxBytes);
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return FutureBuilder<Uint8List?>(
        future: _webLoadFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return ColoredBox(
              color: Colors.grey.shade200,
              child: Center(
                child: SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: widget.accentColor,
                  ),
                ),
              ),
            );
          }
          if (snapshot.hasError) {
            debugPrint(
              '[ProfilePhoto][UI] Storage.getData ERROR: ${snapshot.error}',
            );
            debugPrint('[ProfilePhoto][UI] stack: ${snapshot.stackTrace}');
            return ColoredBox(
              color: widget.accentColor.withValues(alpha: 0.15),
              child: Icon(
                Icons.person_rounded,
                size: 52,
                color: widget.accentColor,
              ),
            );
          }
          final bytes = snapshot.data;
          if (bytes == null || bytes.isEmpty) {
            debugPrint('[ProfilePhoto][UI] Storage.getData empty bytes');
            return ColoredBox(
              color: widget.accentColor.withValues(alpha: 0.15),
              child: Icon(
                Icons.person_rounded,
                size: 52,
                color: widget.accentColor,
              ),
            );
          }
          debugPrint(
            '[ProfilePhoto][UI] ProfileAvatarImage web OK bytes=${bytes.length}',
          );
          return Image.memory(
            bytes,
            width: widget.size,
            height: widget.size,
            fit: BoxFit.cover,
            alignment: Alignment.center,
            gaplessPlayback: true,
            filterQuality: FilterQuality.medium,
            errorBuilder: (context, error, stackTrace) {
              debugPrint('[ProfilePhoto][UI] Image.memory error: $error');
              return ColoredBox(
                color: widget.accentColor.withValues(alpha: 0.15),
                child: Icon(
                  Icons.person_rounded,
                  size: 52,
                  color: widget.accentColor,
                ),
              );
            },
          );
        },
      );
    }

    debugPrint(
      '[ProfilePhoto][UI] ProfileAvatarImage mobile: Image.network url=${widget.url}',
    );
    return Image.network(
      widget.url,
      key: ValueKey(widget.url),
      width: widget.size,
      height: widget.size,
      fit: BoxFit.cover,
      alignment: Alignment.center,
      gaplessPlayback: true,
      filterQuality: FilterQuality.medium,
      loadingBuilder: (context, child, progress) {
        if (progress == null) {
          debugPrint('[ProfilePhoto][UI] Image.network loading complete');
          return child;
        }
        debugPrint(
          '[ProfilePhoto][UI] Image.network loading '
          'cumulativeBytes=${progress.cumulativeBytesLoaded} '
          'expectedTotal=${progress.expectedTotalBytes}',
        );
        return ColoredBox(
          color: Colors.grey.shade200,
          child: Center(
            child: SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: widget.accentColor,
              ),
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        debugPrint(
          '[ProfilePhoto][UI] Image.network ERROR url=${widget.url} error=$error',
        );
        debugPrint('[ProfilePhoto][UI] Image.network stack: $stackTrace');
        return ColoredBox(
          color: widget.accentColor.withValues(alpha: 0.15),
          child: Icon(
            Icons.person_rounded,
            size: 52,
            color: widget.accentColor,
          ),
        );
      },
    );
  }
}

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Rounded photo block used for stories, cards and thumbnails.
///
/// It shows an asset or network image. If the image is missing it shows a
/// soft gradient placeholder so the layout never breaks.
class AppMediaCover extends StatelessWidget {
  const AppMediaCover({
    super.key,
    this.asset,
    this.url,
    this.width,
    this.height,
    this.radius = 16,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.semanticLabel,
    this.child,
  });

  final String? asset;
  final String? url;
  final double? width;
  final double? height;
  final double radius;
  final BoxFit fit;
  final Alignment alignment;
  final String? semanticLabel;
  final Widget? child;

  Widget _placeholder() {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2F8BFF), AppColors.navy],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.music_note_rounded,
          color: Colors.white54,
          size: 34,
        ),
      ),
    );
  }

  Widget _image() {
    if (asset != null) {
      return Image.asset(
        asset!,
        width: width,
        height: height,
        fit: fit,
        alignment: alignment,
        semanticLabel: semanticLabel,
        errorBuilder: (_, _, _) => _placeholder(),
      );
    }
    if (url != null && url!.isNotEmpty) {
      return Image.network(
        url!,
        width: width,
        height: height,
        fit: fit,
        alignment: alignment,
        semanticLabel: semanticLabel,
        errorBuilder: (_, _, _) => _placeholder(),
      );
    }
    return _placeholder();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            _image(),
            ?child,
          ],
        ),
      ),
    );
  }
}

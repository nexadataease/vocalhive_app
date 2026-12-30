// Camera / gallery picker and an image widget that shows bundled assets and
// picked photos alike.
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'vh_navigation.dart';

/// Asks "Camera or gallery?", then returns the chosen photo paths.
/// Returns an empty list when the user cancels or access is refused.
Future<List<String>> pickPhotos(
  BuildContext context, {
  bool multiple = false,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final source = await showVhSheet<ImageSource>(
    context: context,
    builder: (_) => const _SourceSheet(),
  );
  if (source == null) return const [];

  // Smaller files keep the feed smooth and uploads quick.
  const maxWidth = 1600.0;
  const quality = 85;
  final picker = ImagePicker();
  try {
    if (multiple && source == ImageSource.gallery) {
      final photos = await picker.pickMultiImage(
        maxWidth: maxWidth,
        imageQuality: quality,
      );
      return [for (final photo in photos) photo.path];
    }
    final photo = await picker.pickImage(
      source: source,
      maxWidth: maxWidth,
      imageQuality: quality,
    );
    return [if (photo != null) photo.path];
  } on PlatformException catch (e) {
    final message = switch (e.code) {
      'camera_access_denied' ||
      'camera_access_denied_without_prompt' ||
      'camera_access_restricted' =>
        'Allow camera access for Vocalhive in your phone settings.',
      'photo_access_denied' ||
      'photo_access_restricted' =>
        'Allow photo access for Vocalhive in your phone settings.',
      _ => source == ImageSource.camera
          ? 'The camera is not available on this device.'
          : 'Could not open your photos. Please try again.',
    };
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
    return const [];
  }
}

/// Shows a bundled asset ("assets/...") or a photo from [pickPhotos].
class VhMediaImage extends StatelessWidget {
  const VhMediaImage(
    this.path, {
    super.key,
    this.width,
    this.height,
    this.cacheWidth,
    this.alignment = Alignment.center,
  });

  final String path;
  final double? width;
  final double? height;
  final int? cacheWidth;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    Widget onError(BuildContext _, Object _, StackTrace? _) => Container(
          width: width,
          height: height,
          color: vh.bgSurfaceBlue,
          alignment: Alignment.center,
          child: Icon(Icons.broken_image_outlined, color: vh.brandBlue),
        );

    if (path.startsWith('assets/')) {
      return Image.asset(
        path,
        width: width,
        height: height,
        cacheWidth: cacheWidth,
        fit: BoxFit.cover,
        alignment: alignment,
        errorBuilder: onError,
      );
    }
    if (kIsWeb) {
      // In a browser a picked photo is a blob: address, not a file.
      return Image.network(
        path,
        width: width,
        height: height,
        fit: BoxFit.cover,
        alignment: alignment,
        errorBuilder: onError,
      );
    }
    return Image.file(
      File(path),
      width: width,
      height: height,
      cacheWidth: cacheWidth,
      fit: BoxFit.cover,
      alignment: alignment,
      errorBuilder: onError,
    );
  }
}

class _SourceSheet extends StatelessWidget {
  const _SourceSheet();

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    Widget option(String label, IconData icon, ImageSource source) => ListTile(
          contentPadding: EdgeInsets.zero,
          leading: CircleAvatar(
            backgroundColor: vh.bgSurfaceBlue,
            child: Icon(icon, color: vh.brandBlue),
          ),
          title: Text(label, style: VhTypography.cardTitle(vh.textPrimary)),
          onTap: () => Navigator.of(context).pop(source),
        );
    return VhSheet(
      title: 'Add a photo',
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            option('Take a photo', Icons.photo_camera, ImageSource.camera),
            option('Choose from gallery', Icons.photo_library, ImageSource.gallery),
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';

import '../../../../config/theme/gen/assets.gen.dart';
import '../../../../domain/models/health_tip.dart';
import '../../../sharedWidgets/app_network_image.dart';

/// Image from asset path or network URL; optional [Hero] for transitions.
/// Network URLs load through [AppNetworkImage] (disk + memory cache, slow shimmer while loading).
class TipImage extends StatelessWidget {
  const TipImage({
    super.key,
    required this.image,
    this.imageSource,
    this.heroTag,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  final String image;

  /// When set, chooses loader; otherwise inferred from [image] prefix (`http`).
  final HealthTipImageSource? imageSource;
  final String? heroTag;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  bool get _isNetwork {
    if (imageSource != null) {
      return imageSource == HealthTipImageSource.network;
    }
    final t = image.trim().toLowerCase();
    return t.startsWith('http://') || t.startsWith('https://');
  }

  Widget _buildCore() {
    if (image.isEmpty) {
      return ColoredBox(
        color: Colors.grey.shade300,
        child: const Center(
          child: Icon(Icons.image_not_supported_outlined, color: Colors.grey),
        ),
      );
    }
    if (_isNetwork) {
      return AppNetworkImage(
        url: image,
        placeholderAssetPath: ProjectAssets.img.logo.path,
        width: width,
        height: height,
        fit: fit,
        slowLoadingShimmer: true,
      );
    }
    return Image.asset(
      image,
      fit: fit,
      errorBuilder: (_, __, ___) => ColoredBox(
        color: Colors.grey.shade200,
        child: const Center(child: Icon(Icons.broken_image_outlined)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget child = _buildCore();
    if (borderRadius != null) {
      child = ClipRRect(borderRadius: borderRadius!, child: child);
    }
    if (heroTag != null) {
      child = Hero(
        tag: heroTag!,
        child: Material(type: MaterialType.transparency, child: child),
      );
    }
    if (width != null || height != null) {
      child = SizedBox(width: width, height: height, child: child);
    }
    return child;
  }
}

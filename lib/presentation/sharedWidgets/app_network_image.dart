import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Network images use [CachedNetworkImage] so bytes stay on disk and in memory cache.
/// Set [slowLoadingShimmer] for a longer shimmer cycle (e.g. health tips).
class AppNetworkImage extends StatelessWidget {
  final String? url;
  final String placeholderAssetPath;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final int? cacheWidth;
  final int? cacheHeight;

  /// When true, shimmer animation runs slower (tip hero / tip cards).
  final bool slowLoadingShimmer;

  const AppNetworkImage({
    super.key,
    required this.url,
    required this.placeholderAssetPath,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.cacheWidth,
    this.cacheHeight,
    this.slowLoadingShimmer = false,
  });

  static const Duration _shimmerSlow = Duration(milliseconds: 2200);
  static const Duration _shimmerNormal = Duration(milliseconds: 1500);

  @override
  Widget build(BuildContext context) {
    final u = (url ?? '').trim();

    if (u.isEmpty) {
      return _clip(
        Image.asset(
          placeholderAssetPath,
          width: width,
          height: height,
          fit: fit,
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = _resolveExtent(width, constraints.maxWidth);
        final h = _resolveExtent(height, constraints.maxHeight);
        final boxW = w ?? (constraints.hasBoundedWidth ? constraints.maxWidth : null);
        final boxH = h ?? (constraints.hasBoundedHeight ? constraints.maxHeight : null);
        final dpr = MediaQuery.devicePixelRatioOf(context);
        final memW = cacheWidth ?? (w != null ? (w * dpr).round() : (boxW != null ? (boxW * dpr).round() : null));
        final memH = cacheHeight ?? (h != null ? (h * dpr).round() : (boxH != null ? (boxH * dpr).round() : null));

        final placeholder = Shimmer.fromColors(
          baseColor: Colors.grey.shade400,
          highlightColor: Colors.grey.shade100,
          period: slowLoadingShimmer ? _shimmerSlow : _shimmerNormal,
          child: Container(
            width: boxW,
            height: boxH,
            color: Colors.white,
          ),
        );

        Widget image = CachedNetworkImage(
          imageUrl: u,
          width: width,
          height: height,
          fit: fit,
          memCacheWidth: memW,
          memCacheHeight: memH,
          fadeInDuration: Duration.zero,
          fadeOutDuration: Duration.zero,
          placeholder: (_, __) => placeholder,
          errorWidget: (_, __, ___) => Image.asset(
            placeholderAssetPath,
            width: width,
            height: height,
            fit: fit,
          ),
        );

        return _clip(image);
      },
    );
  }

  double? _resolveExtent(double? value, double maxExtent) {
    if (value == null || value == double.infinity) {
      if (maxExtent.isFinite) return maxExtent;
      return null;
    }
    return value;
  }

  Widget _clip(Widget child) {
    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: child);
    }
    return child;
  }
}

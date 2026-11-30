import 'package:flutter/material.dart';

/// Product / banner image with a graceful placeholder when decoding fails.
class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.imageAsset,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
  });

  final String imageAsset;
  final BoxFit fit;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      imageAsset,
      fit: fit,
      width: width,
      height: height,
      gaplessPlayback: true,
      errorBuilder: (context, error, stackTrace) => const ImagePlaceholder(),
    );
  }
}

class ImagePlaceholder extends StatelessWidget {
  const ImagePlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      color: scheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Icon(
        Icons.image_not_supported_outlined,
        color: scheme.onSurfaceVariant,
        size: 28,
      ),
    );
  }
}

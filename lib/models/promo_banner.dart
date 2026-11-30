/// A promotional banner shown in the home page carousel.
class PromoBanner {
  const PromoBanner({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.imageAsset,
    required this.ctaLabel,
    this.categoryId,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final String imageAsset;
  final String ctaLabel;

  /// Category to open when the banner is tapped, if any.
  final String? categoryId;
}

import 'package:flutter/material.dart';

class RecipeThumbnail extends StatelessWidget {
  const RecipeThumbnail({
    super.key,
    required this.imageUrl,
    this.width = 72,
    this.height = 72,
    this.borderRadius = 16,
    this.iconSize = 30,
  });

  final String? imageUrl;
  final double width;
  final double height;
  final double borderRadius;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final source = imageUrl ?? '';
    final isNetwork =
        source.startsWith('http://') || source.startsWith('https://');

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        width: width,
        height: height,
        color: Colors.white,
        child: source.isEmpty
            ? const _FallbackAsset()
            : isNetwork
                ? Image.network(
                    source,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const _FallbackAsset(),
                  )
                : Image.asset(
                    source,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const _FallbackAsset(),
                  ),
      ),
    );
  }
}

class _FallbackAsset extends StatelessWidget {
  const _FallbackAsset();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFECEFEA),
      alignment: Alignment.center,
      child: const Icon(
        Icons.image_not_supported,
        color: Color(0xFF6B7D73),
      ),
    );
  }
}

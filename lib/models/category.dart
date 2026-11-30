import 'package:flutter/material.dart';

/// A top-level product category (Electronics, Fashion, ...).
class Category {
  const Category({
    required this.id,
    required this.name,
    required this.imageAsset,
    required this.icon,
    required this.color,
  });

  final String id;
  final String name;
  final String imageAsset;
  final IconData icon;
  final Color color;
}

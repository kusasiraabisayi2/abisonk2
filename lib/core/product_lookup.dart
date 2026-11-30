import '../models/product.dart';

/// Resolves a product id to a product (used when restoring persisted data).
typedef ProductLookup = Product? Function(String id);

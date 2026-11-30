import 'package:duka/core/catalog_filter.dart';
import 'package:duka/core/formatters.dart';
import 'package:duka/core/pricing.dart';
import 'package:duka/data/catalog_repository.dart';
import 'package:duka/data/promo_repository.dart';
import 'package:duka/models/order.dart';
import 'package:duka/models/product.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Formatters', () {
    test('formats prices with thousands separators', () {
      expect(Formatters.price(289000), 'UGX 289,000');
      expect(Formatters.price(0), 'UGX 0');
      expect(Formatters.price(1150000.0), 'UGX 1,150,000');
      expect(Formatters.price(999.6), 'UGX 1,000');
    });

    test('formats numbers including negatives', () {
      expect(Formatters.number(12), '12');
      expect(Formatters.number(1234), '1,234');
      expect(Formatters.number(1000000), '1,000,000');
      expect(Formatters.number(-45000), '-45,000');
    });

    test('compacts large counts', () {
      expect(Formatters.compact(999), '999');
      expect(Formatters.compact(1000), '1k');
      expect(Formatters.compact(1240), '1.2k');
      expect(Formatters.compact(23000), '23k');
      expect(Formatters.compact(230000), '230k');
    });

    test('formats dates and times', () {
      final date = DateTime(2026, 11, 30, 9, 5);
      expect(Formatters.date(date), '30 Nov 2026');
      expect(Formatters.time(date), '09:05');
      expect(Formatters.dateTime(date), '30 Nov 2026, 09:05');
    });

    test('derives initials and pluralises counts', () {
      expect(Formatters.initials('Abisayi Kusasira'), 'AK');
      expect(Formatters.initials('abisayi'), 'A');
      expect(Formatters.initials('  '), '?');
      expect(Formatters.count(1, 'item'), '1 item');
      expect(Formatters.count(3, 'item'), '3 items');
    });

    test('greets by time of day', () {
      expect(Formatters.greeting(DateTime(2026, 1, 1, 8)), 'Good morning');
      expect(Formatters.greeting(DateTime(2026, 1, 1, 13)), 'Good afternoon');
      expect(Formatters.greeting(DateTime(2026, 1, 1, 20)), 'Good evening');
    });
  });

  group('PricingCalculator', () {
    const standard = DeliveryMethod.standard;
    const express = DeliveryMethod.express;

    test('free standard shipping above the threshold', () {
      final totals = PricingCalculator.totals(
        subtotal: 100000,
        promo: null,
        delivery: standard,
      );
      expect(totals.discount, 0);
      expect(totals.shipping, 0);
      expect(totals.total, 100000);
    });

    test('charges the delivery fee below the threshold', () {
      expect(
        PricingCalculator.totals(
          subtotal: 50000,
          promo: null,
          delivery: standard,
        ).total,
        53000,
      );
      expect(
        PricingCalculator.totals(
          subtotal: 50000,
          promo: null,
          delivery: express,
        ).total,
        57000,
      );
    });

    test('applies percentage promo before shipping', () {
      final promo = PromoRepository.byCode('DUKA10');
      final totals = PricingCalculator.totals(
        subtotal: 50000,
        promo: promo,
        delivery: standard,
      );
      expect(totals.discount, 5000);
      expect(totals.payableSubtotal, 45000);
      expect(totals.shipping, 3000);
      expect(totals.total, 48000);
    });

    test('fixed promo never exceeds the subtotal', () {
      final promo = PromoRepository.byCode('WELCOME5');
      final totals = PricingCalculator.totals(
        subtotal: 60000,
        promo: promo,
        delivery: standard,
      );
      expect(totals.discount, 5000);
      expect(totals.total, 58000);

      final capped = PricingCalculator.totals(
        subtotal: 3000,
        promo: promo,
        delivery: standard,
      );
      expect(capped.discount, 3000);
      expect(capped.total, 3000);
    });

    test('free shipping promo waives the delivery fee', () {
      final promo = PromoRepository.byCode('FREESHIP');
      final totals = PricingCalculator.totals(
        subtotal: 20000,
        promo: promo,
        delivery: express,
      );
      expect(totals.discount, 0);
      expect(totals.shipping, 0);
      expect(totals.total, 20000);
    });
  });

  group('PromoRepository', () {
    test('accepts known codes case-insensitively', () {
      final result = PromoRepository.validate(' duka10 ', 10000);
      expect(result.isSuccess, isTrue);
      expect(result.promo?.code, 'DUKA10');
    });

    test('rejects codes whose minimum subtotal is not met', () {
      final result = PromoRepository.validate('WELCOME5', 40000);
      expect(result.isSuccess, isFalse);
      expect(result.message, contains('UGX 50,000'));
    });

    test('rejects unknown and empty codes', () {
      expect(PromoRepository.validate('NOPE', 100000).isSuccess, isFalse);
      expect(PromoRepository.validate('   ', 100000).isSuccess, isFalse);
      expect(PromoRepository.validate('NOPE', 100000).message, contains('NOPE'));
    });
  });

  group('filterProducts', () {
    final products = CatalogRepository.products;

    test('searches across name, description and tags', () {
      final coffee = filterProducts(
        products,
        query: '  Coffee ',
        sort: SortOption.popular,
      );
      expect(coffee, hasLength(1));
      expect(coffee.single.id, 'coffee');

      final audio = filterProducts(
        products,
        query: 'bluetooth',
        sort: SortOption.popular,
      );
      expect(
        audio.map((product) => product.id),
        containsAll(['speaker', 'earbuds']),
      );
    });

    test('filters by category', () {
      final fashion = filterProducts(
        products,
        query: '',
        sort: SortOption.popular,
        categoryId: 'fashion',
      );
      expect(fashion, isNotEmpty);
      expect(fashion.every((product) => product.categoryId == 'fashion'), isTrue);
    });

    test('sorts by price, rating, popularity and novelty', () {
      final ascending = filterProducts(
        products,
        query: '',
        sort: SortOption.priceLowToHigh,
      );
      final prices = ascending.map((product) => product.price).toList();
      expect(prices, orderedEquals([...prices]..sort()));

      final descending = filterProducts(
        products,
        query: '',
        sort: SortOption.priceHighToLow,
      );
      expect(descending.first.price, greaterThanOrEqualTo(descending.last.price));

      final byRating = filterProducts(products, query: '', sort: SortOption.rating);
      expect(byRating.first.rating, greaterThanOrEqualTo(byRating.last.rating));

      final popular = filterProducts(products, query: '', sort: SortOption.popular);
      expect(popular.first.soldCount, greaterThanOrEqualTo(popular.last.soldCount));

      final newest = filterProducts(products, query: '', sort: SortOption.newest);
      expect(newest.first.ageInDays, lessThanOrEqualTo(newest.last.ageInDays));
      expect(
        newest.take(3).map((product) => product.tag),
        everyElement(ProductTag.newArrival),
      );
    });

    test('applies rating, price and stock filters', () {
      final highlyRated = filterProducts(
        products,
        query: '',
        sort: SortOption.popular,
        minRating: 4.8,
      );
      expect(highlyRated, isNotEmpty);
      expect(highlyRated.every((product) => product.rating >= 4.8), isTrue);

      final cheap = filterProducts(
        products,
        query: '',
        sort: SortOption.priceLowToHigh,
        maxPrice: 30000,
      );
      expect(cheap, isNotEmpty);
      expect(cheap.every((product) => product.price <= 30000), isTrue);

      final ranged = filterProducts(
        products,
        query: '',
        sort: SortOption.priceLowToHigh,
        minPrice: 40000,
        maxPrice: 100000,
      );
      expect(
        ranged.every((product) => product.price >= 40000 && product.price <= 100000),
        isTrue,
      );
      expect(ranged, isNotEmpty);

      final inStock = filterProducts(
        products,
        query: '',
        sort: SortOption.popular,
        inStockOnly: true,
      );
      expect(inStock, hasLength(products.length));
    });

    test('combines filters and reports nothing when they conflict', () {
      final result = filterProducts(
        products,
        query: 'coffee',
        categoryId: 'fashion',
        sort: SortOption.popular,
      );
      expect(result, isEmpty);
    });
  });

  group('Catalogue', () {
    test('has unique ids and valid images', () {
      final ids = CatalogRepository.products.map((product) => product.id).toSet();
      expect(ids, hasLength(CatalogRepository.products.length));
      expect(CatalogRepository.products, hasLength(24));
      expect(CatalogRepository.categories, hasLength(6));
      for (final product in CatalogRepository.products) {
        expect(product.imageAsset, startsWith('assets/images/products/'));
        expect(CatalogRepository.categoryById(product.categoryId), isNotNull);
        expect(product.reviewCount, greaterThan(0));
        if (product.oldPrice != null) {
          expect(product.oldPrice, greaterThan(product.price));
        }
      }
    });

    test('discount percent is derived from the old price', () {
      final headphones = CatalogRepository.productById('headphones')!;
      expect(headphones.discountPercent, 17);
      expect(headphones.hasDiscount, isTrue);
      expect(CatalogRepository.productById('speaker')!.hasDiscount, isFalse);
    });

    test('generates deterministic reviews per product', () {
      final product = CatalogRepository.productById('serum')!;
      final first = CatalogRepository.reviewsFor(product);
      final second = CatalogRepository.reviewsFor(product);
      expect(first.map((review) => review.author), second.map((review) => review.author));
      expect(first.length, greaterThanOrEqualTo(3));
      expect(first.length, lessThanOrEqualTo(5));
      expect(first.every((review) => review.rating >= 1 && review.rating <= 5), isTrue);
    });
  });
}

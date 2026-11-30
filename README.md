# Duka 🛍️ — Flutter E‑Commerce App

**Duka** ("shop" in Swahili) is a complete, production-style mobile e-commerce app built with **Flutter & Dart**. It implements the full shopping journey — browsing, search & filters, product variants, cart with promo codes, checkout with mobile-money payments, order tracking, favourites and profile settings — with an offline-first local persistence layer and a polished Material 3 UI in light and dark themes.

> Prices are in Ugandan Shilling (UGX) and the catalogue has a Ugandan flavour (Ankara prints, Mt. Elgon coffee, MTN MoMo / Airtel Money), but everything is data-driven and easy to re-skin.

---

## ✨ Features

| Area | What you get |
| --- | --- |
| **Home** | Greeting header, tappable search bar, auto-playing promo banner carousel, "Shop by category" tiles, **flash sale with live countdown**, "Popular right now" grid, "New arrivals" rail, pull-to-refresh, shimmer skeleton while loading |
| **Explore** | Full-text search (name, description, tags), category chips, sort menu (popular / newest / price ↑↓ / rating), filter sheet (price range slider, minimum rating, in-stock only) with live result count |
| **Product detail** | Collapsing image header, discount badge, rating & review count, expandable description, colour swatches & size pills (sizes are validated), quantity stepper with stock awareness, delivery/returns info, reviews list, **Add to cart** / **Buy now** |
| **Cart** | Per-line quantity steppers, remove/clear with confirmation, free-delivery progress bar, **promo codes** (`DUKA10`, `WELCOME5`, `FREESHIP`), live totals, sticky checkout bar |
| **Checkout** | Saved-address picker + "add new address" form, standard vs express delivery, payment method (MTN MoMo, Airtel Money, card, cash on delivery) with phone validation, order summary, animated "placing order" dialog |
| **Orders** | Success screen with animated check, order history with status filter chips, order detail with tracking timeline, items, delivery & payment info, **reorder** and **cancel** (while still processing) |
| **Favourites** | Heart toggles everywhere, dedicated wishlist tab/grid |
| **Profile** | Editable profile, saved addresses, appearance (system / light / dark), notification toggle, help & FAQ sheet, about dialog, "reset demo data" |
| **Platform** | Light & dark Material 3 themes, responsive layouts (2 → 4 grid columns on wide screens), mouse-drag scrolling on web, bottom navigation with live cart badge |

## 🧱 Architecture

```
lib/
├── main.dart                  # entry point: boots providers, runs the app
├── app.dart                   # MaterialApp, theme switching, MultiProvider
├── core/
│   ├── app_navigator.dart     # root-navigator push/pop helpers
│   ├── catalog_filter.dart    # pure search / filter / sort pipeline
│   ├── formatters.dart        # UGX currency, dates, counts, greetings
│   ├── pricing.dart           # discounts, shipping thresholds, totals
│   ├── product_lookup.dart    # typedef used to rehydrate persisted ids
│   └── theme/                 # AppColors palette + light/dark ThemeData
├── models/                    # Product, Category, CartItem, Order, Address,
│                              # PromoCode, PromoBanner, Review
├── data/                      # "backend":
│   ├── catalog_repository.dart# 24 products, 6 categories, banners, reviews
│   ├── promo_repository.dart  # promo code validation
│   ├── demo_data.dart         # seeded profile / sample orders
│   └── local_stores.dart      # SharedPreferences-backed stores (JSON)
├── providers/                 # ChangeNotifier state (package:provider)
│   ├── catalog_provider.dart  # products + explore search/filter/sort state
│   ├── cart_provider.dart     # items, promo, totals, persistence
│   ├── favorites_provider.dart# wishlist ids, persistence
│   ├── orders_provider.dart   # place / cancel / reorder, persistence
│   ├── profile_provider.dart  # user, addresses, notifications
│   ├── theme_provider.dart    # ThemeMode, persistence
│   ├── main_shell_provider.dart # active tab + navigation intents
│   └── app_providers.dart     # composition root (wire everything, restore state)
├── screens/                   # Home, Explore, ProductDetail, Cart, Checkout,
│                              # OrderSuccess, Orders, OrderDetail, Favorites,
│                              # Profile, MainShell (bottom tabs)
└── widgets/                   # reusable UI: ProductCard, BannerCarousel,
                               # CountdownTimer, QuantitySelector, AppButton,
                               # ShimmerBox, OrderTimeline, sheets/dialogs…
```

**Design principles**

- **Pure core, thin UI.** Pricing, filtering and formatting live in `lib/core` as plain functions/classes with no Flutter widget dependencies, so they are trivially unit-testable.
- **State is explicit.** Each feature owns a `ChangeNotifier`; screens `watch` what they render and `read` in callbacks. No `setState` sprawl for shared state.
- **Persistence behind an interface.** Providers talk to small store classes (`CartStore`, `OrdersStore`, …) backed by `shared_preferences`, which makes swapping in Hive/SQLite/REST a localised change.
- **Mock backend, real shapes.** `CatalogRepository` simulates latency and exposes the same API a real repository would.

## 🚀 Getting started

```bash
# 1. Install Flutter (3.24+; CI uses 3.29.x) — https://flutter.dev/get-started
flutter --version

# 2. Get packages
flutter pub get

# 3. Run
flutter run                 # connected device / emulator
flutter run -d chrome       # web
```

Platform folders (`android/`, `ios/`, `web/`, …) are included. If you ever need to regenerate missing ones: `tool/generate_platforms.sh` (runs `flutter create` for absent platforms only and applies the "Duka" display names).

### Build

```bash
flutter build apk --release      # Android
flutter build ios --release      # macOS + Xcode
flutter build web --release      # Web
```

## 🧪 Testing & CI

```bash
flutter analyze
flutter test
```

The 50+ tests cover pricing rules, promo validation, the filter/sort pipeline, formatters, every provider (including persistence round-trips through mocked `shared_preferences`) and four widget tests driving the real app (tab navigation, search, add-to-cart, favourites, buy-now → checkout).

GitHub Actions ([`.github/workflows/ci.yml`](.github/workflows/ci.yml)) runs on every push/PR: `flutter analyze` → `flutter test` → `flutter build web` → `flutter build apk --debug`. The web build is uploaded as an artifact and deployed to **GitHub Pages** (`https://<user>.github.io/abisonk2/`) so the app can be tried in a browser — enable it once under *Settings → Pages → Source: GitHub Actions* (the deploy job is non-blocking until then).

> Tip: a commit whose message contains `[preview]` makes CI also copy the web build into `preview/web/` (git-ignored locally) and commit it, so a checkout can serve the app statically without GitHub Pages.

## 🔑 Demo data

| What | Value |
| --- | --- |
| Promo codes | `DUKA10` (10 % off) · `WELCOME5` (UGX 5,000 off ≥ UGX 50,000) · `FREESHIP` |
| Free delivery | Orders ≥ UGX 100,000 (standard UGX 3,000 / express UGX 7,000 otherwise) |
| Mobile money phone | any `+256 7XX XXX XXX` / `0XXXXXXXXX` number |
| Seeded content | one saved address and two sample orders so the orders flow is explorable; **Profile → Reset demo data** restores this state |

## 📦 Dependencies

- [`provider`](https://pub.dev/packages/provider) — state management
- [`shared_preferences`](https://pub.dev/packages/shared_preferences) — local persistence
- `flutter_lints` — static analysis rules (strict casts/inference, unawaited-future checks, …)

No other runtime packages: images are bundled assets, icons are Material, formatting is hand-rolled.

## 📄 License

Demo project — use it freely as a starting point for your own store.

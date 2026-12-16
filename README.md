# VMart — Imported Atelier (Flutter Customer App)

A customer-facing Flutter Android shopping application for an imported goods boutique specializing in **chocolates, skincare, and cosmetics**. Built with a **Material 3** ("Atelier Rose") design system, local JSON demo data, `Provider` state management, and a clean service-layer boundary ready for future REST API integration with `dio`.

> **Demo Notice:** Authentication, inventory, delivery fees, payment gateway outcomes, and order statuses in this repository are simulated locally for UI demonstration. Do not treat `shared_preferences` demo persistence or mock payment screens as production security or payment processing.

---

## Features

- **Guest Browsing & Discovery:**
  - Browse curated featured picks, filter by origin country, and explore the full catalogue without signing in.
  - Live search by product name, brand, or origin country, plus category chips (`All`, `Chocolates`, `Skincare`, `Cosmetics`), origin filters, and max-price filtering.
- **Imported-Goods Product Details:**
  - Origin country badges, explicit `Verified import` indicators, expiry/PAO notes, stock availability, and pack-size/shade variants with per-variant pricing and stock fallback.
- **Variant-Aware Bag & Per-User Cart Persistence:**
  - Same product with different variants is tracked as separate cart lines.
  - Guest bag items merge seamlessly upon login.
  - Logged-in user cart items are persisted per user, hidden on logout, and restored automatically when the user signs back in.
- **Auth-Gated Checkout & Mock Payment:**
  - Guests are prompted to sign in (or register a demo account) when opening **Profile** or proceeding to **Checkout**.
  - Checkout supports saved/new delivery addresses, **Cash on Delivery**, and a **Simulated Online Payment** gateway (`Success`, `Failure`, `Cancel` simulation).
- **Customer Account & Orders:**
  - Profile screen (`Nadim Rahman`), **My Orders** history, **Order Detail** with a 4-step static status stepper (`Placed`, `Confirmed`, `Out for Delivery`, `Delivered`), **Saved Addresses**, and **Wishlist** with one-tap `Move to bag`.

---

## Tech Stack

| Package / Tool | Purpose |
|---|---|
| **Flutter SDK (`3.47.8`+) / Dart (`3.13.7`+)** | Cross-platform UI framework (targeting Android `com.vmart.app`) |
| `provider` | App state management via `ChangeNotifier` and `ChangeNotifierProxyProvider` |
| `shared_preferences` | Lightweight local persistence for demo session, per-user cart, and wishlist IDs |
| `intl` | BDT (`৳`) currency and order date formatting |
| `google_fonts` | `Bodoni Moda`, `Raleway`, and `Source Code Pro` typography |

---

## Architecture & Project Structure

Data flows strictly in one direction:

```text
Screen / Widget  -->  Provider (UI state)  -->  Service (rootBundle JSON now / Dio API later)
```

`rootBundle` asset loading is isolated inside `lib/services/` so screens and providers remain independent of the underlying data source.

```text
assets/
  data/
    products.json                 # 12 demo imported products across 3 categories
    demo_user.json                # Demo customer (Nadim Rahman), addresses, and sample orders
  UI Design/                      # Reference HTML/Tailwind UI specs

lib/
  main.dart                       # App entry point
  app/
    app.dart                      # MultiProvider setup & MaterialApp
    theme.dart                    # Atelier Rose Material 3 ColorScheme & typography
  models/                         # Plain Dart models with fromJson / toJson
  services/                       # ProductService, AuthService, OrderService
  providers/                      # ProductProvider, AuthProvider, CartProvider, WishlistProvider, OrderProvider
  screens/                        # MainShell, Home, Explore, ProductDetail, Cart, Login, Checkout, Payment, Profile, Orders, Addresses, Wishlist
  widgets/                        # Reusable UI components (ProductCard, OriginBadge, QuantityStepper, etc.)
  utils/                          # AppConstants & CurrencyFormatter (BDT)

test/
  models_test.dart                # Model parsing & variant fallback tests
  cart_provider_test.dart         # Variant cart lines & logout/login persistence tests
  service_test.dart               # Mock service tests
  widget_test.dart                # App smoke test
```

---

## Prerequisites

- **Flutter SDK** (`>= 3.47.x`, Dart `>= 3.13.x`) — [Install Flutter](https://docs.flutter.dev/get-started/install)
- **Android Studio** with Android SDK & an Android Emulator (or a physical Android device with USB debugging enabled)
- **Java 17** (configured automatically by Android Studio / Flutter Gradle plugin)
- **Git**

Verify your environment before running:

```bash
flutter doctor
```

---

## Setup Guide

1. **Clone the repository**

   ```bash
   git clone <your-repo-url>
   cd vmart
   ```

2. **Install dependencies**

   ```bash
   flutter pub get
   ```

3. **Run static analysis and tests**

   ```bash
   flutter analyze
   flutter test
   ```

4. **Launch on an Android Emulator or Device**

   ```bash
   flutter devices
   flutter run
   ```

5. **Build a Debug APK**

   ```bash
   flutter build apk --debug
   ```

   The generated APK will be located at `build/app/outputs/flutter-apk/app-debug.apk`.

> **Windows Note:** If your Pub Cache is on `C:\` and this project is on another drive (e.g., `D:\`), `android/gradle.properties` includes `kotlin.incremental=false` to prevent Kotlin incremental cache cross-drive path errors during Gradle builds.

---

## Demo Credentials

Use the **Use Demo** button on the Sign In screen, or enter:

- **Name:** `Nadim Rahman`
- **Email:** `demo@vmart.com`
- **Password:** `password123`

---

## Migrating to a Live Backend (`dio`)

When your backend REST API is ready:

1. Add `dio` to `pubspec.yaml`.
2. Replace the `rootBundle.loadString(...)` calls inside `lib/services/product_service.dart`, `lib/services/auth_service.dart`, and `lib/services/order_service.dart` with HTTP requests while keeping the same public method signatures.
3. Replace `shared_preferences` demo session persistence in `AuthService` with secure token storage (`flutter_secure_storage`) and real authentication.
4. Remove the `Use Demo` helper and `PaymentGatewayScreen` simulation controls before any production release.

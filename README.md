# store

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.


# Dependecies install 
flutter pub get

# Run project
flutter run

```
store/
├── android/
├── ios/
├── web/
├── linux/
├── macos/
├── windows/
├── assets/
│   └── logo.png
├── lib/
│   ├── main.dart
│   ├── models/
│   │   ├── order_model.dart
│   │   └── products.dart         <-- already has `isFavorite`
│   ├── providers/
│   │   ├── auth_provider.dart
│   │   ├── cart_provider.dart
│   │   ├── product_provider.dart
│   │   └── favorite_provider.dart  <-- NEW
│   ├── services/
│   │   ├── auth_service.dart
│   │   ├── api_service.dart
│   │   ├── cart_service.dart
│   │   ├── database_service.dart
│   │   ├── product_service.dart
│   │   └── api_service.dart
│   ├── screens/
│   │   ├── home_screen.dart       <-- UPDATED with favorite tab
│   │   ├── detail_screen.dart
│   │   ├── checkout_screen.dart
│   │   ├── confirm_checkout_screen.dart
│   │   ├── cart_screen.dart
│   │   ├── payment_screen.dart
│   │   ├── login_screen.dart
│   │   ├── signup_screen.dart
│   │   ├── profile_screen.dart
│   │   └── favorites_screen.dart  <-- NEW
│   ├── widgets/
│   │   ├── cart_item.dart
│   │   └── product_card.dart      <-- UPDATED with favorite button
│   ├── theme/
│   │   ├── colors.dart
│   │   └── not yet.dart     
├── pubspec.yaml
└── README.md

```
oeunnuphea@gmail.com
xxx@gmail.com
x@gmail.com
a@gmail.com
!123Phea
flutter run -d chrome
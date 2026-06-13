# cluemap

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## 開発・ビルド方法

環境（Flavor）ごとに起動コマンドが異なります。

### 開発環境 (Dev)
```bash
flutter run --flavor dev --dart-define=FLAVOR=dev | grep -v "lockHardwareCanvas"

```

### Profile（例）
```bash
flutter run --profile --flavor dev --dart-define=FLAVOR=dev | grep -v "lockHardwareCanvas"
```

### 本番環境 (Prod)
```bash
flutter run --flavor prod --dart-define=FLAVOR=prod
```

### ビルド (App Store / Play Store 用)

#### Android (App Bundle)
```bash
flutter build appbundle --flavor prod --dart-define=FLAVOR=prod
```

#### iOS
```bash
flutter build ios --flavor prod --dart-define=FLAVOR=prod
```

### lockHardwareCanvasを非表示方法
```bash
flutter run | grep -v "lockHardwareCanvas"
```
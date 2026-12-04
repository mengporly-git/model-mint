# ModelMint

ModelMint is a Flutter web app that converts JSON into null-safe Dart models. It generates classes for nested objects, infers field types from the sample data, and adds `fromJson` factories with guarded type conversion and defaults.

## Generate a model

1. Paste a JSON object or an array of objects into **JSON input**, or load the built-in example.
2. Enter a name for the root class. With **Live** enabled, the output updates as you type. You can also select **Generate**.
3. Select **Copy** to copy the Dart source. Both editors display line numbers, and generated classes place their constructors before their fields.

## Run locally

Install Flutter with Dart 3.13.4 or newer, and install Chrome for web development.

```sh
flutter pub get
flutter run -d chrome
```

## Check and build

```sh
flutter analyze
flutter test
flutter build web
```

Flutter writes the web build to `build/web/`. For a GitHub Pages build served at `/model-mint/`, run `flutter build web --base-href /model-mint/`.

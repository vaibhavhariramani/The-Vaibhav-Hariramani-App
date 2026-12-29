# The Vaibhav Hariramani App

Articles and projects by Vaibhav Hariramani, in a native app that can be read offline.

## Features

- Articles bundled in the app, with search and topics
- Save articles for later
- Projects with links to the code and videos
- About page with contact links

## Screenshots

<img src="docs/screenshots/articles.png" width="220" alt="Articles"> <img src="docs/screenshots/article.png" width="220" alt="Reading an article"> <img src="docs/screenshots/projects.png" width="220" alt="Projects"> <img src="docs/screenshots/about.png" width="220" alt="About">

## Built with

Flutter 3.47, Dart 3. Android 7.0 (API 24) or newer, targeting Android 16 (API 36).

## Run it

```sh
flutter pub get
flutter run
```

Run the checks with `flutter analyze` and `flutter test`.

## Release build

Create `android/key.properties` (it is git-ignored) with `storeFile`, `storePassword`, `keyAlias` and `keyPassword` for your upload key, then run:

```sh
flutter build appbundle --release
```

## Updating the articles

`tool/import_articles.py` imports the Markdown files from a checkout of the [blogs](https://github.com/vaibhavhariramani/blogs) repository.

## Older versions

The earlier WebView versions are kept as APK files in this repository, with their screenshots in `version1` and `version2.0`.

## Privacy

See [PRIVACY.md](PRIVACY.md).

## Author

Made by Vaibhav Hariramani. [Portfolio](https://vaibhavhariramani.github.io/) · [LinkedIn](https://www.linkedin.com/in/vaibhav-hariramani-087488186/) · [GitHub](https://github.com/vaibhavhariramani)

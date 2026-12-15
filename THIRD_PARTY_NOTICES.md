# Distribution notices

Original Lo Shu source, data and artwork are offered under the [MIT license](LICENSE) to the extent rights exist. The design includes traditional mathematical figures. Images are described in [Artwork](docs/ARTWORK.md). The Kushi lecture is referenced only. No recording, transcript or book is distributed.

## Flutter application

The generated runners derive from Flutter templates. See [Flutter BSD license](assets/licenses/flutter-BSD.txt). Flutter collects notices for its engine, fonts, Material icons, framework, and Dart packages in the application’s `NOTICES.Z` bundle. See **Settings → Licenses** for the in-app reader. `app/pubspec.lock` pins the package graph, including material_ui, printing, pdf, archive, file_selector and intl. Platform-specific implementations retain their own licenses.

The following typefaces use the SIL Open Font License 1.1. Their full notices are stored with the application and in the source.

* [Lora](https://github.com/google/fonts/tree/99c71a05dd6b9e1224bd42d3ecef52ad91f72f65/ofl/lora) is the original variable font. See [Lora license](assets/licenses/lora-OFL.txt).
* [Source Sans 3](https://github.com/adobe-fonts/source-sans/tree/6ff242b93a9b863cbe55a27630e0d2d26bcc11de/TTF) is bundled as unmodified regular and bold TTF files. See [Source Sans license](assets/licenses/SourceSans3-OFL.md).
* [Noto Sans Symbols 2](https://github.com/google/fonts/tree/99c71a05dd6b9e1224bd42d3ecef52ad91f72f65/ofl/notosanssymbols2) was subset with fontTools to U+2630 through U+2637. See [Noto license](assets/licenses/notosanssymbols2-OFL.txt).

## Desktop packages

* [PDFium builds by Benoit Blanchon](https://github.com/bblanchon/pdfium-binaries/releases/tag/chromium%2F8206) provide rasterization for desktop printing. The Windows and Linux packages contain the distributor's license and the supplied component notices in `Licenses/PDFium.txt` and `Licenses/PDFium/`.
* Windows uses unmodified app-local Microsoft VC runtime DLLs from the [Visual Studio redistribution list](https://learn.microsoft.com/en-us/visualstudio/releases/2026/redistribution), under Microsoft's terms. [Flutter's Windows packaging guide](https://docs.flutter.dev/platform-integration/windows/building) identifies these three files. The installer uses [NSIS](https://nsis.sourceforge.io/License). Installer and runtime code retain their respective copyrights.
* The Linux AppImage uses the [Type 2 runtime](https://github.com/AppImage/type2-runtime/tree/fedfad51acc2860b2916a1eef32ba4a500ff31ef), including musl, libfuse, squashfuse, zstd and zlib. See [runtime terms](assets/licenses/type2-runtime.txt). Included runtime and FUSE source archives, component notices and the runtime build instructions allow replacement of the launcher. Files can be extracted without mounting via `--appimage-extract`. No restriction is imposed on replacing or debugging the library. GTK, GLib and system graphics drivers remain distribution packages.

## Python

The wheel has no third-party runtime dependency. Its shared profile and translation data use the project license.

References to external repositories and downloads document sources used at build time. The calculator requires no account or internet service at runtime.

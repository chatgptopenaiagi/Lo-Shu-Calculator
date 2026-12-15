# Architecture

[Lo Shu Calculator](../README.md)　/　**English** · [Română](ro/ARCHITECTURE.md) · [Deutsch](de/ARCHITECTURE.md)

## Why two runtimes

Flutter shares a responsive interface across Windows, Android and Linux. Each runner opens local resources and delegates file or print dialogs to the host. A Python backend would add another runtime to every installation. A single shared calculation library would also reduce the independence of the cross-check. The Python package therefore runs separately, with no GUI dependency. There is no local server, database, network client or embedded interpreter in the calculator.

## Data flow

1. `app/lib/widgets/date_form.dart` collects civil fields. `mathematics/annual.dart` validates the Gregorian date, computes the adjusted year and supplies both the residue and digit explanations. The system date is used for the future label. `Year` uses signed decimal text for arbitrary offsets, addition and lazy ranges.
2. `core/catalog.dart` loads the local `shared/lo_shu_data/` catalog via the Flutter path package. Python loads the same JSON resources using `importlib.resources`. A language change reformats the existing calculation. `core/session.dart` stores session values in memory.
3. `mathematics/square.dart` supplies geometry and group relationships to the screens. Transformed grids leave the original associations intact.
4. `reports/` produces document bytes, including structured DOCX parts and embedded PDF fonts. `services/files.dart` uses a desktop picker or the Android method channel. The native Android provider accepts only the current read-only PDF URI. The print service handles system previews.
5. The CLI and Python API implement the arithmetic in `python/src/lo_shu_calculator/`. Cross-language data travels through [vectors](../shared/test-vectors/) and [schema definitions](../shared/schemas/) at test time.

## Extending the project

Add a locale to the catalog, register it in the runtime language lists and add CLI strings, profile fields, export samples and narrow-screen tests. Preserve stable JSON identifiers. Treat changes to serialized data as API changes. Compare a new formula with an independent oracle and [verify it](VERIFICATION.md) before updating expected outputs. Keep cultural interpretation separate from mathematical evidence.

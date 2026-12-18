# Architecture notes

## Runtime

Flutter desktop owns the native window, widget tree, layout, input, animation and chart rendering. There is no browser runtime in the app shell.

## Layers

- `features/`: route-level screens and feature-specific UI state.
- `domain/`: deterministic points, lap-time and Monte Carlo rules plus view models.
- `data/database/`: Drift schema and SQLite connection.
- `data/repositories/`: transaction boundaries, import deduplication, snapshot and backup restoration.
- `core/services/`: file import, image storage, backup and static site export.
- `core/providers.dart`: dependency injection and asynchronous snapshot providers.

## Persistence

Drift generates `app_database.g.dart` during build. SQLite stores drivers, races, results and import batches. Foreign keys and WAL are enabled. Database files live in the user's Documents directory, not beside the application executable.

## Import lifecycle

1. File Picker opens the native Windows dialog.
2. CSV is parsed by a quote-aware parser; Excel is decoded asynchronously by `excel_plus`.
3. The user reviews rows, pilot associations, photos, event name/date and venue.
4. Repository validates selection and inserts within one SQLite transaction.
5. A unique `(raceId, driverId)` constraint and duplicate check prevent repeated race results.
6. Snapshot providers are invalidated after successful commit.

## GitHub Pages export

The export service reads the current SQLite snapshot and bundles the KGV/Dream Car map PNGs as data URIs. Local pilot photos are embedded in the generated single-file `index.html`. The HTML file is a publication artifact only; it is not used to render the desktop application.

## Tests

- Points table and lap-time parsing.
- Monte Carlo deterministic seed behavior.
- CSV parsing with semicolon-delimited Portuguese headers.

Build and test commands are documented in the root README.

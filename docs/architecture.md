# Architecture

## Goals

1. **One codebase, three data modes.** Offline, online and hybrid apps share
   every screen, bloc and repository contract.
2. **Readable in an afternoon.** A new developer opens `core/` and
   `features/customers/` and understands the whole pattern.
3. **Hard to misuse.** Sealed types, typed failures and lints make the wrong
   thing fail to compile.

## Layers

```text
presentation   pages, widgets, blocs/cubits      knows: domain
     │
domain         entities, repository interfaces,  knows: kit_core only
     │         validation (pure Dart)
     ▲
data           tables, DTOs, data sources,       knows: domain, kit_*
               repository implementations
```

Dependencies point **inward**. The domain never imports Flutter, Drift, Dio or
JSON. Data implements the domain's interfaces. Presentation only talks to the
domain's interfaces.

## TailorBook layout

Business data (customers, measurements, orders, payments, expenses, the
garment catalog) is shared by many screens, so it lives once in `lib/core/`
and features stay thin presentation layers on top of it:

```text
lib/core/
├── domain/
│   ├── catalog/      garment_library, measurement_fields, style_options
│   ├── entities/     customer, measurement, order, payment, business_profile…
│   └── repositories/ interfaces (CustomerRepository, OrderRepository…)
├── data/
│   ├── local/        tailor_tables.dart (Drift), codecs.dart
│   └── repositories/ local_*_repository.dart (offline, Drift)
└── presentation/     theme, ShopCubit (profile + catalog), formats, shared
                      widgets, routes.dart (AppRoutes), pdf_kit

lib/features/customers/          (the reference feature)
├── presentation/
│   ├── list/customers_cubit.dart
│   ├── editor/customer_editor_cubit.dart
│   ├── detail/customer_detail_cubit.dart
│   └── pages/…  widgets/…
└── customers_module.dart        ← registers cubits and routes
```

Features never import each other; they navigate with `AppRoutes` and share
data through the `lib/core` repositories, registered by `CoreModule`.

Use cases are **not** created by default. Add `domain/usecases/` only when an
operation coordinates several repositories or holds real business rules —
never as a pass-through.

## Composition root

`lib/app/` is the only place that knows about all features:

- `app_modules.dart` — the list of `FeatureModule`s (= the app)
- `di/injector.dart` — registers core services per data mode, then each module
- `router/` — builds tabs and routes from the modules
- `database/app_database.dart` — lists every feature's tables

Features never import each other. If two features must cooperate, define an
interface in the feature that needs it and wire the implementation in
`lib/app/`.

## State management

| Use | When |
|---|---|
| `Cubit` | Simple flows: load, filter, toggle (`CustomersCubit`) |
| `Bloc` | Events need concurrency control (`NoteEditorBloc` uses `droppable()` so double-taps save once) |

Rules:

- State classes are immutable (`Equatable`), with an explicit `status` enum.
- One-off effects (snackbar, navigation) go through `BlocListener`, keyed on a
  state change — never through callbacks into widgets.
- Blocs receive repositories through the constructor; they never call `di`.
- Streams from the database are the default — a save anywhere updates every
  screen.

## Errors

Repositories return `Result<T>` (`Ok` / `Err`), never throw. Every failure is
one of the sealed `Failure` types in `kit_core`. The UI maps them to translated
text in exactly one place (`shared/presentation/failure_message.dart`). Adding
a new failure type breaks the build until it has a message.

Uncaught errors (Flutter, async, bloc) are caught by `bootstrap()` and sent to
the logger and an optional `ErrorReporter` (Sentry / Crashlytics).

## Data modes

| | offline | online | hybrid |
|---|---|---|---|
| Repository | `LocalFirst…` | `RemoteFirst…` | `LocalFirst…` |
| Write path | DB | server → DB cache | DB + outbox (one transaction) |
| Read path | DB stream | DB stream (refresh pulls) | DB stream |
| Works without internet | ✓ | read-only cache | ✓ |
| Registered extras | — | `ApiClient`, `TokenStore` | + `SyncEngine`, `OutboxStore` |

Ids are UUID v7 generated on the device; timestamps are UTC; deletes are soft
(tombstones). These hold **in every mode**, so upgrading an offline app to
hybrid needs no data migration.

## Configuration

All environment values come from `env/<name>.json` via
`--dart-define-from-file`. No URL, key or flag is hard-coded. Secrets never go
in the app — anything private (AI keys, payment secrets) sits behind your
backend.

## Packages vs app

Code goes into a `kit_*` package only when **two or more apps** need it
unchanged. Until then it lives in the app. Packages are versioned; bump the
version and note the change when you edit one.

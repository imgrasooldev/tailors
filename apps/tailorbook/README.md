# TailorBook — Digital Tailoring & Measurement Manager

An offline-first Flutter app for tailors, boutiques, bridal and suit makers,
alteration shops and home stitching businesses. No account, no server, no
internet permission: the shop's whole diary lives in an SQLite database on
the phone.

## What it does (v1)

| Area | Highlights |
|---|---|
| Shop setup | Welcome screens, shop profile, country → currency & unit, English / اردو |
| Dashboard | Today's deliveries, overdue, ready for pickup, monthly income, outstanding, weekly bookings, workshop pipeline |
| Customers | Profiles, WhatsApp, VIP, family members, duplicate-phone warning, ledger |
| Measurements | 50 garment templates (Pakistani, Indian, Arabic, formal & office, western, African, bridal, kids, uniforms, sportswear, alterations), custom garments & fields, inches / cm with ¼ ½ ¾, every version kept and comparable, WhatsApp share, PDF sheet |
| Orders | Multi-piece orders with design choices, measurement snapshot per piece, advance / payments / refunds, discount, express surcharge, tax, PDF invoice (A4, A5, 80 mm thermal), WhatsApp messages, delivery reminders |
| Workshop | Kanban board: received → cutting → stitching → finishing → trial → ready |
| Business | Garment prices & visibility, expenses, profit reports |
| Safety | App lock (fingerprint / face), backup & restore file, Android Auto Backup |

## Run

```powershell
flutter run --dart-define-from-file=env/dev.json
```

## Code map

```text
lib/
├── core/                 business core shared by every feature
│   ├── domain/           catalog (garments, fields, styles), entities, repository interfaces
│   ├── data/             Drift tables + local repositories
│   └── presentation/     theme, ShopCubit, formatters, shared widgets, PDF kit, routes
├── features/             dashboard, customers, measurements, orders, workshop,
│                         business, onboarding, settings, backup, app_lock, …
├── app/                  composition root: modules, DI, router, database
└── l10n/parts/           strings per feature → `dart run tool/merge_arb.dart && flutter gen-l10n`
```

Features never import each other; they meet in `lib/core` (repository
interfaces) and navigate with `AppRoutes`.

Publishing: [docs/play-store.md](../../docs/play-store.md).

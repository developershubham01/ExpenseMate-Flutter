# ExpenseMate — Flutter Product & Engineering Documentation

A lightweight, privacy-first expense tracker for Android and iOS. This documentation pack is the implementation source of truth for product scope, UI/UX, architecture, database, permissions, testing, and every reusable screen component.

## Product principles
- **Fast first:** adding an expense should take only a few taps.
- **Lightweight:** no heavyweight state, animation, chart, or background service unless it provides clear value.
- **Offline-friendly:** cache essential data locally and queue safe writes for later sync.
- **Privacy-first:** collect only what a feature needs; never request broad permissions by default.
- **Accessible:** readable contrast, scalable text, semantic labels, and large touch targets.
- **Bevel-inspired, not copied:** use calm pastel accents, generous whitespace, rounded geometry, crisp typography, and restrained gradients, adapted for a finance product.

## Recommended stack
- Flutter stable + Dart
- Material 3
- Riverpod for state management
- GoRouter for navigation
- Supabase Auth + PostgreSQL + RLS
- `fl_chart` only for charts
- `shared_preferences` for simple preferences
- `sqflite` or `drift` only if robust offline relational storage is required
- `flutter_local_notifications` for local reminders
- `image_picker` for optional receipt attachment
- `google_mlkit_text_recognition` only in the optional receipt OCR module
- `local_auth` for optional biometric app lock
- `pdf` and `csv` for exports

Do not add packages until a feature needs them. Pin compatible versions and review package maintenance before adoption.

## Documentation map
- `DESIGN.md` — design system, tokens, dark mode, responsive rules
- `ARCHITECTURE.md` — app structure and engineering principles
- `DATABASE.md` — schema, indexes, RLS, data integrity
- `PERMISSIONS.md` — Android/iOS permission matrix and just-in-time prompts
- `SECURITY_PRIVACY.md` — secrets, data minimization, privacy controls
- `OFFLINE_SYNC.md` — caching, queueing, conflict rules
- `TESTING.md` — quality strategy and acceptance criteria
- `RELEASE.md` — build, store readiness, monitoring
- `sections/` — screen and feature specifications
- `components/` — reusable UI component specifications

## Build order
1. Foundation, theme, routing, app shell.
2. Onboarding and authentication.
3. Dashboard and transaction CRUD.
4. Categories, accounts, budgets.
5. Analytics, reports, savings goals.
6. Reminders and recurring transactions.
7. Optional receipt attachment/OCR and biometric lock.
8. Offline sync hardening, tests, release.

## Definition of done for every feature
- UI states: loading, success, empty, error, offline, disabled.
- Input validation and accessible semantics.
- Unit/widget/integration tests.
- RLS and ownership checks where data is remote.
- No secrets in the client.
- No unnecessary permission requests.
- Works in both light and dark themes.

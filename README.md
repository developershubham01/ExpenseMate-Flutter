# ExpenseMate-Flutter

A lightweight, privacy-first personal finance and expense tracker built with **Flutter** and **Dart**. Designed with a calm, Bevel-inspired aesthetic, complete light and dark themes, responsive multi-device layouts (320dp compact mobile through tablet and desktop), and a Supabase + local persistence backend.

---

## Screenshots

### Mobile (Light & Dark Themes)

| Home Dashboard | Activity & Filters | Monthly Budgets |
| :---: | :---: | :---: |
| <img src="docs/screenshots/dashboard_light.png" width="240" alt="Home Dashboard" /> | <img src="docs/screenshots/transactions_light.png" width="240" alt="Activity & Filters" /> | <img src="docs/screenshots/budgets_light.png" width="240" alt="Monthly Budgets" /> |

| Analytics & Reports (Light) | Analytics & Reports (Dark) |
| :---: | :---: |
| <img src="docs/screenshots/reports_light.png" width="240" alt="Analytics & Reports Light" /> | <img src="docs/screenshots/reports_dark.png" width="240" alt="Analytics & Reports Dark" /> |

### Tablet & Desktop Responsive Layout (`NavigationRail`)

<img src="docs/screenshots/tablet_reports.png" width="760" alt="Tablet Responsive Layout" />

---

## Key Features

- **Onboarding & Authentication**
  - Clean onboarding flow, sign-in, registration, and neutral password reset.
  - Works seamlessly with Supabase Auth or offline local session fallback.
- **Responsive Dashboard**
  - Net balance summary card, monthly income/expense mini cards, daily spending trend line chart (`fl_chart`), active budget status preview, and recent transactions.
  - Adapts automatically from single-column mobile to a two-column dashboard with a side `NavigationRail` on tablets/desktops (`>= 640dp` / `>= 720dp`).
- **Transactions & Transfers**
  - Add, edit, and delete expenses, income, and account-to-account transfers.
  - Filter by transaction type, category, and keyword search; grouped by relative date headers (`Today`, `Yesterday`, etc.).
  - Dedicated atomic transfer entries are strictly excluded from income and expense totals.
- **Categories**
  - 18 pre-seeded system default categories across expenses and income, plus custom category creation with icon and color pickers.
- **Accounts & Wallets**
  - Multi-account management (Bank, Cash, UPI/Digital Wallet, Card, Other) with opening balances and inter-account transfers.
- **Budgets**
  - Monthly overall and per-category spending limits with threshold-aware progress bars (normal, approaching limit `>= 75%`, exceeded) and normalized end-of-day period boundaries.
- **Analytics & Reports**
  - Category spending pie chart with accessible text summary, percentage breakdown list, and CSV export.
- **Savings Goals**
  - Create target-date savings goals, track progress percentages, and record contributions.
- **Settings & Personalization**
  - Preferred currency selector (`USD`, `EUR`, `GBP`, `INR`, `JPY`, `CAD`, `AUD`), theme switcher (`System`, `Light`, `Dark`), privacy-first disclosure, and account deletion.

---

## Design System & Architecture

- **Design Direction**: Calm pastel accents, generous spacing, 1px subtle borders, tabular figures (`fontFeatures: [FontFeature.tabularFigures()]`) for all monetary amounts and dates, and system-native typography (`SF Pro` on Apple platforms, `Roboto` on Android) to minimize bundle size.
- **Theme Extension**: Complete Light and Dark color tokens implemented via `ThemeExtension<AppColors>` in `lib/core/theme/app_colors.dart` and `lib/core/theme/app_theme.dart`.
- **State Management & Routing**:
  - `flutter_riverpod` (`Notifier` / `AsyncNotifier`) for predictable, lightweight state management.
  - `go_router` (`StatefulShellRoute.indexedStack`) for stateful tab preservation across Home, Activity, Budgets, and Reports.
- **Permissions Policy**:
  - Minimal baseline permissions only (`INTERNET`, `ACCESS_NETWORK_STATE` in `android/app/src/main/AndroidManifest.xml`). No SMS reading, location tracking, or broad storage permissions.

---

## Tech Stack

| Layer | Package / Tool |
|---|---|
| Framework | Flutter (Dart `^3.13.2`) |
| UI System | Material 3 + Custom `AppColors` ThemeExtension |
| State Management | `flutter_riverpod` (`^3.4.3`) |
| Navigation | `go_router` (`^18.1.2`) |
| Backend & Auth | `supabase_flutter` (`^2.18.3`) + PostgreSQL RLS |
| Local Persistence | `shared_preferences` (`^2.5.6`) |
| Charts | `fl_chart` (`^1.3.0`) |
| Formatting & IDs | `intl` (`^0.20.3`), `uuid` (`^4.6.0`) |

---

## Project Structure

```text
├── lib/
│   ├── main.dart
│   ├── app/                  # App root, bootstrap, GoRouter, adaptive AppShell
│   ├── core/
│   │   ├── config/           # Supabase configuration
│   │   ├── formatting/       # MoneyFormatter & DateFormatter (tabular-ready)
│   │   ├── theme/            # AppColors, AppTheme (light/dark), AppTypography, ThemeProvider
│   │   └── widgets/          # Reusable UI components (AppButton, AppCard, AppTextField, etc.)
│   └── features/
│       ├── accounts/         # Multi-account wallets & transfers
│       ├── analytics/        # Reports, category breakdown, CSV export
│       ├── auth/             # Onboarding, login, register, password reset
│       ├── budgets/          # Overall & category monthly budgets
│       ├── categories/       # Default & custom categories
│       ├── dashboard/        # Responsive home dashboard & spending trend chart
│       ├── goals/            # Savings goals & contributions
│       ├── settings/         # Currency, theme mode, privacy info, account actions
│       └── transactions/     # Transaction CRUD, search, & filters
├── supabase/
│   └── migrations/
│       └── 20261101_init_schema.sql  # Full PostgreSQL schema & RLS policies
├── test/
│   ├── unit/                 # MoneyFormatter, validation, & responsive layout tests
│   └── widget_test.dart      # Design system widget tests
├── sections/                 # Feature & screen specifications
└── components/               # Reusable component specifications
```

---

## Getting Started

### Prerequisites
- Flutter SDK (stable, Dart `>= 3.13.2`)
- Android Studio / Xcode / Chrome (depending on target platform)
- Optional: A Supabase project if using remote cloud sync

### Installation

```bash
git clone https://github.com/developershubham01/ExpenseMate-Flutter.git
cd ExpenseMate-Flutter
flutter pub get
```

### Running the App

- **Android / iOS**:
  ```bash
  flutter run
  ```
- **Web (Chrome)**:
  ```bash
  flutter run -d chrome
  ```
- **Windows Desktop**:
  ```bash
  flutter run -d windows
  ```

### Supabase Setup (Optional)

ExpenseMate works out of the box with local persistence (`SharedPreferences`). To enable cloud authentication and PostgreSQL sync:
1. Run `supabase/migrations/20261101_init_schema.sql` in your Supabase SQL Editor.
2. Provide your Supabase URL and anon key via `--dart-define`:
   ```bash
   flutter run --dart-define=SUPABASE_URL=https://your-project.supabase.co --dart-define=SUPABASE_ANON_KEY=your-anon-key
   ```

---

## Verification & Testing

Run static analysis and the test suite:

```bash
flutter analyze
flutter test
```

Test coverage includes:
- `test/unit/money_formatter_test.dart` — currency parsing and signed formatting
- `test/unit/transaction_validation_test.dart` — date boundary & validation logic
- `test/unit/responsive_layout_test.dart` — 320dp compact mobile, 360dp phone, and 1024dp tablet constraint checks
- `test/widget_test.dart` — core design system components (`AppButton`, `BudgetProgressBar`, `TransactionTile`, `AppEmptyState`)

---

## Documentation Index

This repository treats its Markdown specification pack as the single source of truth:

- [`DESIGN.md`](DESIGN.md) — design system, color tokens, typography, spacing, dark mode, responsive rules
- [`ARCHITECTURE.md`](ARCHITECTURE.md) — app structure and engineering principles
- [`DATABASE.md`](DATABASE.md) — schema, indexes, RLS, data integrity
- [`PERMISSIONS.md`](PERMISSIONS.md) — Android/iOS permission matrix and just-in-time prompts
- [`SECURITY_PRIVACY.md`](SECURITY_PRIVACY.md) — secrets, data minimization, privacy controls
- [`OFFLINE_SYNC.md`](OFFLINE_SYNC.md) — caching, queueing, conflict rules
- [`TESTING.md`](TESTING.md) — quality strategy and acceptance criteria
- [`RELEASE.md`](RELEASE.md) — build, store readiness, monitoring
- [`sections/`](sections/) — screen and feature specifications
- [`components/`](components/) — reusable UI component specifications

# Architecture

## Pattern
Use feature-first Clean Architecture with pragmatic boundaries. Avoid creating abstractions for trivial one-line operations, but keep widgets independent from database clients.

## Suggested tree
```text
lib/
  main.dart
  app/
    app.dart
    router.dart
    bootstrap.dart
  core/
    config/
    errors/
    formatting/
    theme/
    widgets/
    services/
  features/
    auth/{data,domain,presentation}/
    dashboard/{data,domain,presentation}/
    transactions/{data,domain,presentation}/
    categories/{data,domain,presentation}/
    accounts/{data,domain,presentation}/
    budgets/{data,domain,presentation}/
    analytics/{data,domain,presentation}/
    goals/{data,domain,presentation}/
    recurring/{data,domain,presentation}/
    settings/{data,domain,presentation}/
    receipt_capture/{data,domain,presentation}/
```

## Layer responsibilities
- Presentation: screens, widgets, controllers/notifiers, view state.
- Domain: entities, repository contracts, use cases only when business logic merits it.
- Data: Supabase/local data sources, DTOs, repository implementations, mappers.
- Core: shared theme, formatting, errors, logging, connectivity, secure configuration.

## State management
Use Riverpod providers. Keep state close to the feature. Prefer immutable state. Do not put widget-specific ephemeral state into global providers.

## Navigation
Use GoRouter with auth-aware redirects. Protect authenticated routes. Preserve intended destination after sign-in where safe.

## Data flow
Widget → notifier/controller → use case/repository → remote/local data source → typed result → state.

## Error handling
Represent expected failures explicitly: validation, unauthenticated, permission denied, network, conflict, not found, and unexpected. Show user-safe messages; log technical details without secrets or financial payloads.

## Lightweight rules
- Use lazy lists and pagination.
- Query only fields needed.
- Aggregate totals in SQL when appropriate.
- Avoid polling; refresh on user action or lifecycle resume.
- Avoid loading all transactions into memory.
- Use image compression and bounded receipt sizes.
- Do not add background isolates or services without profiling evidence.

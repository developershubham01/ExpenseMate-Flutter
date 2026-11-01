# App Shell & Navigation

## Structure
Use a `Scaffold` with `NavigationBar` and four destinations: Home, Transactions, Budgets, Reports. Place Add Transaction as a prominent FAB or app-bar action. Profile and settings are reachable from the dashboard app bar/avatar.

## Routes
- `/splash`
- `/onboarding`
- `/auth/login`
- `/auth/register`
- `/home`
- `/transactions`
- `/transactions/add`
- `/transactions/:id`
- `/budgets`
- `/budgets/add`
- `/reports`
- `/accounts`
- `/categories`
- `/goals`
- `/settings`
- `/settings/security`

## UX
- Preserve tab state when switching tabs.
- Use deep links only for safe destinations.
- Auth redirect must not leak private page content.
- Back navigation should preserve form state where appropriate.
- FAB must have semantic label “Add transaction”.

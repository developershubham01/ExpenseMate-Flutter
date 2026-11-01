# Database Specification

Use PostgreSQL via Supabase. All user-owned rows must include `user_id` and enforce ownership with RLS. Use `NUMERIC(14,2)` for monetary values, never floating-point. Store timestamps in UTC; render in the user's locale/time zone.

## Tables
1. `profiles`: id references `auth.users`, display_name, preferred_currency, timezone, created_at, updated_at.
2. `accounts`: id, user_id, name, type (cash/bank/upi/card/other), opening_balance, currency, archived_at, created_at.
3. `categories`: id, user_id nullable for system defaults, name, transaction_type (income/expense), icon_key, color_key, is_default, created_at.
4. `transactions`: id, user_id, account_id, category_id, type, amount, currency, description, merchant, payment_method, occurred_at, created_at, updated_at, deleted_at.
5. `budgets`: id, user_id, category_id nullable for overall budget, amount, currency, period_start, period_end, created_at.
6. `savings_goals`: id, user_id, name, target_amount, current_amount or derived contributions, currency, target_date, status.
7. `goal_contributions`: id, user_id, goal_id, amount, occurred_at, note.
8. `recurring_rules`: id, user_id, account_id, category_id, type, amount, frequency, start_date, end_date, next_run_at, is_active.
9. `reminder_preferences`: id, user_id, budget_alerts, weekly_summary, reminder_time, timezone.
10. `user_settings`: user_id, theme_mode, locale, currency, biometric_enabled, updated_at.

## Integrity rules
- Amount must be greater than zero.
- Type must be one of the supported enum/check values.
- Account, category, budget, and goal references must belong to the same user or be an allowed system default.
- A transfer must be represented as a paired, atomic operation or a dedicated transfer record; never count transfers as income/expense.
- Soft delete only where recovery is needed; otherwise use explicit deletion policy.
- Avoid storing computed balance redundantly unless updates are transactional and reconciled.

## Indexes
- `(user_id, occurred_at DESC)` on transactions.
- `(user_id, type, occurred_at DESC)` on transactions.
- `(user_id, category_id, occurred_at DESC)` on transactions.
- `(user_id, period_start, period_end)` on budgets.
- `(user_id, is_active, next_run_at)` on recurring_rules.

## RLS
Enable RLS on every table. Policies should scope SELECT/INSERT/UPDATE/DELETE to `auth.uid() = user_id`. For `profiles`, use `id = auth.uid()`. System categories may be readable by all authenticated users but must not be mutable by clients. Add ownership validation for related foreign keys; a matching user_id on the row alone is not sufficient.

## Migrations
Keep SQL migrations in `supabase/migrations/`. Test policies with two different test users. Do not rely only on client-side filtering. Never put the Supabase service-role key in the Flutter app.

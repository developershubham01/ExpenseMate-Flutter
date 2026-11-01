# Testing Strategy

## Unit tests
- Amount validation and decimal handling.
- Currency formatting and locale.
- Income/expense totals.
- Budget usage and remaining amount.
- Date range boundaries and time zones.
- Recurring schedule calculations.
- Transfer exclusion from income/expense totals.

## Widget tests
- Dashboard loading/empty/error states.
- Add transaction validation.
- Category selection.
- Budget progress.
- Theme switching.
- Accessible labels and tap targets.

## Integration tests
- Sign up/sign in/sign out.
- Create, edit, delete transaction.
- Create account and category.
- Create budget and verify progress.
- Export report.
- Permission denied fallback.
- Offline queued write and sync.
- Account deletion.

## Security tests
- User A cannot read or mutate User B rows.
- User cannot attach another user's account/category IDs.
- Anonymous user cannot access private rows.
- Client cannot mutate system categories.
- No privileged secrets in source, assets, or release bundle.

## Acceptance criteria
- No critical analyzer errors.
- No crash on 320dp width.
- Both themes pass visual QA.
- All form errors are actionable.
- Transactions are not duplicated after retry.
- Dashboard totals match database aggregation.
- App remains usable when optional permissions are denied.

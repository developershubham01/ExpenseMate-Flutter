# Dashboard

## Information hierarchy
1. Greeting, selected period, profile/settings shortcut.
2. Available balance or net cash position (clearly define calculation).
3. Income and expense summary cards.
4. Spending trend chart.
5. Budget status and alert.
6. Recent transactions.
7. Quick actions.

## Components
- `BalanceSummaryCard`
- `IncomeExpenseMiniCard`
- `PeriodSelector`
- `SpendingTrendChart`
- `BudgetOverviewCard`
- `RecentTransactionList`
- `QuickActionButton`

## States
Loading skeleton; first-use empty state with Add transaction CTA; offline cached state; error with retry.

## Rules
Do not call net worth “balance” unless account balances are reliably reconciled. Transfers must not inflate income or expenses.

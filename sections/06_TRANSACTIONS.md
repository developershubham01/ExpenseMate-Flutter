# Transactions

## List
- Group by date.
- Show merchant/description, category, account, amount, and type.
- Search description/merchant.
- Filter date, type, category, account, and amount range.
- Paginate; do not fetch all history.

## Create/edit form
Fields: type, amount, date/time, category, account, payment method, merchant/description, optional note, optional receipt.
- Default date is today.
- Amount keypad uses decimal input and selected currency.
- Category list is filtered by transaction type.
- Save button is fixed above keyboard when practical.
- Confirm destructive delete; support undo only if backend semantics are safe.

## Validation
Amount > 0; currency precision respected; category/account ownership validated server-side.

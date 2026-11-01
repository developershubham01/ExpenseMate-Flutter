# Offline & Sync Strategy

## MVP approach
Keep the app usable when offline for viewing recently cached data and drafting transactions. Avoid promising full multi-device offline conflict resolution until it is implemented and tested.

## Rules
- Cache dashboard summaries and a bounded recent transaction window.
- Queue locally created/edited transactions with client-generated UUIDs.
- Show pending/synced/failed status.
- Retry with exponential backoff and jitter when connectivity returns.
- Make writes idempotent using stable client-generated IDs or idempotency keys.
- Do not silently overwrite a newer server edit.
- On conflict, compare `updated_at`; ask the user or apply a documented last-write policy for non-financial metadata only.
- Financial balance changes must be performed atomically on the server or derived from ledger entries.
- Never treat a failed sync as a successful save; show pending status clearly.
- Provide manual retry.

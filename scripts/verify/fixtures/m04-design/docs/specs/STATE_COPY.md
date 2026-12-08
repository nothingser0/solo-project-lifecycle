# State Copy Contract

## Empty States
- First-use: No invoices yet. Create your first invoice to start tracking monthly totals.
- User-cleared: All draft invoices were archived. Create a new invoice or restore from archive.
- No-results: No invoices match the active search or status filter. Reset filters to view all items.

## Layered Error & Recovery Copy
- Validation: Check the highlighted fields and enter a valid positive amount before submitting.
- Network / Timeout: Could not load latest invoice totals. Retry or inspect your connection.

## Success & Destructive Confirmations
- Save success: Invoice saved and totals refreshed.
- Delete confirm: Type DELETE to remove invoice permanently; undo toast stays visible for 8 seconds.

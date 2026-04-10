---
title: Purchase Bot Race Condition
category: concepts
tags: [ebay, automation, concurrency, bug-pattern]
sources: [projects/ebay-automation]
summary: >-
  Double purchase caused by gap between sheet scan and status write. Fixed with two-layer guard: .lock file + immediate status pre-mark before spawning worker.
provenance:
  extracted: 0.7
  inferred: 0.3
  ambiguous: 0.0
created: 2026-04-10
updated: 2026-04-10
---

# Purchase Bot Race Condition

## The Bug

`auto_purchase_bot.py` scans Google Sheets for orders with status "Ожидает покупки". When it finds one, it spawns a worker thread that eventually writes "Закупается" to the sheet — but only **after** running `assign_checkout_info()`, which takes minutes. ^[extracted]

During this gap, another bot instance (claudeclaw) scanned the same sheet, saw the order still as "Ожидает покупки", and started a second checkout. Result: **double purchase on the same order.** ^[extracted]

## The Fix: Two-Layer Guard

### Layer 1: Filesystem Lock (cross-process)

Before dispatching a worker, create `state/cvv_pending/<order_id>.lock`. Any bot instance checks for this file before processing an order. ^[extracted]

### Layer 2: Immediate Sheet Pre-Mark

Write "Закупается" to the sheet **before** spawning the thread, not inside it:

```python
lock_file.write_text(order_id)           # Layer 1
ws.update_cell(row, 20, "Закупается")   # Layer 2 — visible to all bots
# THEN spawn worker thread
```

If the pre-mark fails, the lock file is cleaned up and the order is skipped. ^[extracted]

### Stale Lock Cleanup

Lock files older than `LOCK_TIMEOUT` (1 hour) are considered stale and cleaned up on the next scan cycle. ^[extracted]

## Pattern

The root cause is a **check-then-act** race: reading status and writing status are not atomic. Google Sheets doesn't support transactions, so the fix uses **pessimistic locking** at two levels (filesystem for same-machine, sheet cell for cross-machine). ^[inferred]

## Related

- [[projects/ebay-automation/ebay-automation]]
- [[concepts/purchase-pipeline-silent-failures]]

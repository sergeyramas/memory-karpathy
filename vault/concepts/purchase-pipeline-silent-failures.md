---
title: Purchase Pipeline Silent Failures
category: concepts
tags: [ebay, automation, observability, bug-pattern]
sources: [projects/ebay-automation]
summary: >-
  Three independent pipeline bugs shared the same failure mode: scripts ran on schedule, logged no errors, but produced zero output. Only detectable via data audit.
provenance:
  extracted: 0.5
  inferred: 0.45
  ambiguous: 0.05
created: 2026-04-10
updated: 2026-04-10
---

# Purchase Pipeline Silent Failures

On 2026-04-09, three pipeline components were discovered to be completely non-functional despite running on schedule and logging successful completions.

## The Three Failures

### 1. finalize_purchase_order.py — Column Index Bug

Searched column B (Date) for eBay Order ID instead of column C. Every lookup returned `None`. Script logged "order not found" and exited cleanly. **Never wrote a single row since deployment.** ^[extracted]

### 2. purchase_email_sync.py — ZIP Parser + Dedup Bug

ZIP parser grabbed product SKUs as ZIP codes ([[concepts/SKU-ZIP-collision]]). First DB record (with NULL prices) matched, subsequent records with real prices were skipped because `supplier_id in all_existing_supp_ids`. **matched=0 every cycle, 358 records cycling forever.** ^[extracted]

### 3. tracking_pipeline.py — No Pending Rows

Ran every 10 minutes, processed GE1 and PE12. All rows with tracking already had "В пути" status (written by tracking_email_sync directly). **0 updates is correct behavior**, but masked the fact that the upload-to-eBay path was untested. ^[inferred]

## The Pattern

All three scripts:
- Ran on schedule (cron + flock working correctly)
- Logged start/finish messages
- Produced zero errors in their log files
- Simply did nothing useful

**Detection required output-level audit** — checking "how many rows were actually updated?" rather than "did the script crash?" ^[inferred]

## Lesson

Process monitoring (is it running?) and error monitoring (did it crash?) are necessary but **not sufficient** for data pipelines. You also need **output monitoring**: did the script produce the expected amount of output? A script that runs successfully and does nothing is the hardest failure to detect. ^[inferred]

Concrete signals that would have caught these earlier:
- Alert if `matched=0` for N consecutive cycles
- Alert if finalize never writes to any row
- Dashboard showing "rows updated per script per day"

## Related

- [[projects/ebay-automation/ebay-automation]]
- [[concepts/SKU-ZIP-collision]]

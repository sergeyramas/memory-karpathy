---
title: SKU-ZIP Collision
category: concepts
tags: [ebay, automation, parsing, bug-pattern]
sources: [projects/ebay-automation]
summary: >-
  5-digit product SKUs (37310, 39220) are indistinguishable from US ZIP codes, causing cross-system failures in email parsing and checkout validation.
provenance:
  extracted: 0.7
  inferred: 0.25
  ambiguous: 0.05
created: 2026-04-10
updated: 2026-04-10
---

# SKU-ZIP Collision

5-digit product SKUs and US ZIP codes occupy the same numeric space. This caused **independent failures** in two unrelated systems simultaneously.

## The Collision

SKUs like `37310`, `39220`, `63260`, `61582` are legitimate ResMed/Philips part numbers that also look like valid US ZIP codes.

## Failure 1: Email Parser (purchase_email_sync.py)

The ZIP extractor used a naive regex `\b(\d{5})\b` to find the shipping ZIP from confirmation emails. When the email body contained product SKU `39220`, the parser grabbed it as the "shipping ZIP" instead of the real destination `37076`.

**Effect:** ZIP mismatch → purchase never matched to sheet row → supplier_id, price, tracking never recorded. ^[extracted]

**Fix:** `_known_skus` exclusion set + priority matching (address keywords first, then fallback excluding known SKUs). ^[extracted]

## Failure 2: Checkout Guard (resmed_supplier_checkout_playwright_stable.py)

The hard variant guard checked whether the expected SKU appeared in the checkout page body text. DHM doesn't display the manufacturer's SKU number on their Shopify checkout page — only the product title. ^[inferred]

**Effect:** `HARD_GUARD_FAIL` on every checkout for SKU 37310 → zero purchases completed. ^[extracted]

**Fix:** URL slug fallback — if SKU not in body text, check whether product URL slug words match the cart content (≥50% word overlap). ^[extracted]

## Pattern

This is a **namespace collision** — two domains (product catalog, postal system) using the same format (5-digit numbers) without namespacing. The fix in both cases was context-aware disambiguation rather than format change. ^[inferred]

## Related

- [[projects/ebay-automation/ebay-automation]]
- [[skills/eBay-email-parsing]]
- [[concepts/purchase-pipeline-silent-failures]]

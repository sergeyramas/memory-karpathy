---
title: Single-File Index Architecture
category: concepts
tags: [architecture, html, design-decision, betaline]
summary: >-
  BetaLine is one 8500-line index.html file, not modular. Block .html files (08_fomo.html, etc.) are archived
  drafts only. Single-file approach prevents accidental overwrites and keeps source of truth unambiguous.
sources: [projects/betaline]
created: 2026-04-10
updated: 2026-04-10
provenance:
  extracted: 1.0
  inferred: 0.0
  ambiguous: 0.0
---

# Single-File Index Architecture

## The Pattern

The entire BetaLine site is **one `index.html` file (~8500 lines)**.

Block files exist:
- `01_hero.html` — Hero section (archived)
- `08_fomo.html` — FOMO block (archived)
- `10_guarantees.html` — Guarantees (archived)
- `13_faq.html` — FAQ (archived)
- ... 13 more

But these are **not deployed**. They serve as:
- **Edit drafts** — easier to edit in isolation
- **Archive/reference** — keep history of each block
- **Fallback** — if something breaks, block source is readable

**The actual source of truth is `index.html`.**

## Why This Design?

### Problem: Data Loss from Overwrites

In early March 2026, an external tool overwrote `index.html`:
- Went from 8547 lines → 4463 lines
- Lost all night edits to multiple sections
- Recovery: used Claude Code file history (`~/.claude/file-history/`)

### Solution: Single File = Single Sync Target

By making `index.html` the only deployed file:
1. **Vercel gets one source** — no confusion about which file is "real"
2. **External tools can't accidentally fragment edits** — all changes tracked in one place
3. **Git diffs are clearer** — one `git add index.html` instead of coordinating 17 files
4. **Block files become reference only** — can't accidentally deploy stale version of a block

## Workflow Consequence

### Before (Multi-file, pre-incident):
```bash
# Edit block file:
vim 08_fomo.html
# Merge into index.html manually (error-prone)
# Deploy: npx vercel --prod
# Problem: easy to forget to merge a change
```

### After (Single-file):
```bash
# Edit ONLY index.html:
vim index.html
# Deploy:
git commit -m "..."
npx vercel --prod
# Simpler, no merge step
```

## Trade-off: File Size vs Simplicity

**Downside:** index.html is 8500+ lines — hard to navigate.

**Upside:** 
- No bundler required (no build step, no `npm install` speed tax)
- No chance of missing a merged change
- One `git show HEAD:index.html` recovers the entire site

For a landing page, simplicity > modularity.

## Related Patterns

- **[[vercel-deployment-rules]]** — strict git/deploy rules that complement this
- **[[block-structure]]** — the 17 sections inside index.html and what each does

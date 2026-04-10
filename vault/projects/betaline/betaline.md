---
title: Betaline AI — Landing Page
aliases: [Betaline, BetalineAI, betaline-ai]
tags: [project, landing-page, ai, saas, vercel, html-css-js]
summary: >-
  Pure HTML/CSS/JS landing page for AI business assistants. Single-file architecture (index.html, 8500+ lines).
  Deployed on Vercel to https://tildastorybrandblocks-three.vercel.app/. Strict git/deployment rules to prevent data loss.
sources:
  - "projects/betaline/CLAUDE.md"
  - "~/.claude/projects/-Users-user-Antigraviti-Betaline-NEW-V1/*.jsonl"
created: 2026-04-09
updated: 2026-04-10
provenance:
  extracted: 0.8
  inferred: 0.15
  ambiguous: 0.05
---

# Betaline AI — Landing Page

Landing page for AI assistant business product. No frameworks — pure vanilla HTML/CSS/JavaScript.

## The Problem This Solves

Traditional frameworks (React, Vue, etc.) add unnecessary complexity for a static/semi-dynamic landing page. BetaLine chose minimal stack to:
- Keep deployment simple (single static file upload)
- Avoid build step fragility
- Maintain direct HTML control for fine-grained styling

## Core Architecture

**[[single-file-index-architecture]]**: The entire site lives in ONE `index.html` file (~8500 lines).

- **Block files** (`08_fomo.html`, `10_guarantees.html`, etc.) are **archived drafts only** — changes there do NOT deploy
- All edits must go into `index.html`
- Block files stay in repo for reference/editing, but the compiled HTML is the source of truth

Why? Previous incident: external tools overwrote `index.html` without checking. Single-file rule prevents accidental loss of cross-section changes.

## Tech Stack

| Layer | Choice | Why |
|---|---|---|
| **Markup** | Vanilla HTML | Static hosting, no compilation |
| **Styling** | CSS (inline + internal) | Direct control, no abstractions |
| **Interactivity** | Vanilla JS | FAQ hover, quiz calculator, carousel |
| **Deployment** | Vercel CLI | Free static hosting, fast CDN |
| **Hosting** | Vercel | `tildastorybrandblocks-three.vercel.app` |
| **Analytics** | Vercel Speed Insights | CDN-served script (not `/_vercel/` path) |

## Deployment & Git Rules

See [[vercel-deployment-rules]]. Critical:
- Git author must be `fantroms@gmail.com` / `sergeyramas`
- Always commit before deploy (`git commit`, then `npx vercel --prod`)
- No uncommitted changes in `index.html` before edits

This project has lost work before due to accidental overwrites. Rules are strict to prevent it.

## Landing Page Sections

See [[block-structure]] for full list. 17 sections in order:

1. **Navbar** (sticky)
2. **Hero** + animated intro
3. **Problems** → **Solutions** → **Bot Examples** (tabbed)
4. **Case Studies** (carousel)
5. **How It Works** (scroll-spy)
6. **Pricing** + **Quiz Calculator**
7. **Demo** (QR + Telegram link)
8. **Floating Operator Button** (Telegram contact)
9. **FOMO Block** (social proof)
10. **Success Stories**
11. **Guarantees** (with `guarantees_v5.png`)
12. **Audit Form**
13. **FAQ** (hover-open, mobile-click)
14. **Footer**

## Key Implementation Details

### FAQ Behavior
- Opens on `mouseenter`, closes on `mouseleave` (desktop)
- Click works on mobile
- First item has button: "Try to confuse the bot" → `https://t.me/BetalineAI_bot`

### Guarantees Image
- Uses raster `assets/guarantees_v5.png` (not SVG shield)
- Version history: v1→v5, each iteration refined

### Telegram Integration
- Bot: `@BetalineAI_bot` (`https://t.me/BetalineAI_bot`)
- Operator: Andrei (floating button) → `https://t.me/Andrei_Stanislavovich`

### Speed Insights
- **MUST** use CDN jsDelivr, not `/_vercel/speed-insights/script.js`
- Previous fix: site was loading blank if Vercel path changed

## Workflow

```bash
# Before any edits:
git status              # Check for uncommitted changes
git log --oneline -5    # See recent commits

# Make changes ONLY in index.html

# After changes:
git add index.html
git commit -m "Description"

# Deploy:
npx vercel --prod
```

## Memory Discipline

Obsidian is the shared memory for this project and for cross-project agent work.

Before starting meaningful work:
- Read the vault root `index.md` and `log.md`
- Read `projects/betaline/betaline.md`
- Follow linked concept pages when the task touches architecture, incidents, or deployment rules

After meaningful work:
- Record new rules, pitfalls, and decisions in Obsidian
- Update `log.md` for notable changes
- Update this project page when persistent project knowledge changes

## Known Pitfalls

- ❌ Editing block files (`08_fomo.html`) instead of `index.html` — changes won't deploy
- ❌ Committing with wrong git author → Vercel rejects deploy
- ❌ Deploying without commit → changes lost
- ❌ Using `/_vercel/` path for Speed Insights → blank page

See [[vercel-deployment-rules]] for recovery steps.

## Related

- [[skills/vercel-deploy]]
- [[skills/Claude-file-history-recovery]]
- [[concepts/Claude-file-history-recovery]]
- [[entities/Sergey-Romashchenko]]

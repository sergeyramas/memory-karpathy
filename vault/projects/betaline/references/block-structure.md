---
title: BetaLine Block Structure — 17 Sections
category: references
tags: [structure, landing-page, html, betaline, components]
summary: >-
  Complete inventory of 17 sections in index.html in order: navbar, hero, problems/solutions, examples, cases,
  how-it-works, pricing, quiz, demo, floating operator, FOMO, success, guarantees, audit form, FAQ, footer.
sources: [projects/betaline]
created: 2026-04-10
updated: 2026-04-10
provenance:
  extracted: 1.0
  inferred: 0.0
  ambiguous: 0.0
---

# BetaLine Block Structure — 17 Sections

Complete landing page, in order. All live in `index.html`, though block files exist as editable drafts/archive.

## Full Sequence

| # | Block File | Section | Type | Key Features |
|---|---|---|---|---|
| 1 | `11_navbar.html` | Sticky Navbar | Navigation | Always visible, sticky position, navigation links |
| 2 | `01_hero.html` | Hero Section | Intro | Headline, animated intro, primary CTA |
| 3 | `02_problems.html` | Problems | Pain Points | List of business problems AI can solve |
| 4 | `04_solutions.html` | Solutions | Value Prop | How BetaLine solves each problem |
| 5 | `04b_bot_examples.html` | Bot Examples | Interactive | Tabbed interface showing bot responses |
| 6 | `05_cases_option_c.html` | Case Studies | Social Proof | Carousel of customer success stories |
| 7 | `03_how_it_works.html` | How It Works | Educational | Scroll-spy animation, step-by-step process |
| 8 | `06_pricing.html` | Pricing | Monetization | Package options, pricing table |
| 9 | `06b_quiz.html` | Quiz Calculator | Lead Magnet | Interactive calculator: features → price estimate |
| 10 | `07_demo.html` | Demo Section | Conversion | QR code + direct Telegram link |
| 11 | `07_telegram_magnet.html` | Floating Operator Button | CTA | Sticky button (bottom-right), links to operator Telegram |
| 12 | `08_fomo.html` | FOMO Block | Social Proof | Urgency/scarcity messaging, social proof |
| 13 | `09_success.html` | Success Stories | Testimonials | Customer testimonials, specific metrics |
| 14 | `10_guarantees.html` | Guarantees | Risk Removal | Product guarantees, uses `assets/guarantees_v5.png` |
| 15 | `08_audit_form.html` | Audit Form | Lead Capture | Form: collect company info for free audit |
| 16 | `13_faq.html` | FAQ (Accordion) | Objection Handling | Hover-to-open (desktop), click (mobile), contains Telegram bot button |
| 17 | `12_footer.html` | Footer | Site Chrome | Links, copyright, final CTAs |

## Key Implementation Notes

### Navbar (1)
- **Sticky:** Always visible while scrolling
- **Links:** Internal section anchors or external (Telegram, etc.)

### Hero (2)
- **Animation:** Intro animation on page load
- **CTA:** Primary call-to-action button

### Problems → Solutions → Examples (3–5)
- **Flow:** Hook the problem, show solution, prove with examples
- **Bot Examples (5):** Tabbed interface — click tabs to see different bot use cases

### Case Studies Carousel (6)
- **Type:** Carousel/slider (swipeable on mobile)
- **Content:** Customer logos, quotes, results

### How It Works (7)
- **Scroll-Spy:** Animation triggers as you scroll to section
- **Steps:** Visual progression through BetaLine process

### Pricing & Quiz (8–9)
- **Pricing (8):** Standard tiered pricing
- **Quiz (9):** Interactive calculator — user selects features, outputs estimated price

### Demo & Floating CTA (10–11)
- **Demo (10):** QR code (scans to Telegram bot) + text link to `https://t.me/BetalineAI_bot`
- **Floating Button (11):** Always visible (bottom-right corner), links to operator `https://t.me/Andrei_Stanislavovich`

### FOMO, Success, Guarantees (12–14)
- **FOMO (12):** Time-based urgency + social proof (e.g., "used by X companies")
- **Success (13):** Specific customer testimonials with metrics
- **Guarantees (14):** Risk-removal messaging, uses raster image `guarantees_v5.png`
  - Previous versions: v1, v2, v3, v4 (evolution of design)

### Audit Form (15)
- **Lead Capture:** Simple form (company name, email, use case)
- **Conversion:** Turns curious visitors into sales leads

### FAQ (16)
- **Interaction:** Hover to open (desktop), click to toggle (mobile)
- **Special:** First item has button → "Try to confuse the bot" → `https://t.me/BetalineAI_bot`
- **Special:** Second item has "Live chat" button → same Telegram bot
- **Accordion:** Only one item open at a time (optional UX pattern)

### Footer (17)
- **Links:** Sitemap, social, Telegram, support
- **Branding:** Logo, copyright

## Related Files

### Images
- `images/` — Block-specific images (zz1-4.png, step_*.png, etc.)
- `assets/guarantees_v5.png` — Raster image for Guarantees section
- Other assets: logos, icons, testimonial photos

### Configuration
- `.vercelignore` — Excludes `env/`, `venv_bg/` from Vercel deployment
- `CLAUDE.md` — Project rules (read by all AI agents)

## Editing Workflow

**To edit a section:**

1. Section is defined in block file (e.g., `08_fomo.html`)
2. Find corresponding section in `index.html` by searching for similar HTML/ID
3. Edit in `index.html` (NOT in block file)
4. Block file acts as reference/archive — changes there don't deploy

**To add new section:**

1. Create new block file (e.g., `14_new_section.html`) with HTML
2. Copy HTML into `index.html` at appropriate position
3. Keep block file for reference

**Deploy:**

```bash
git add index.html
git commit -m "Section X: describe change"
npx vercel --prod
```

## Related

- [[betaline]] — main project overview
- [[single-file-index-architecture]] — why everything is in index.html
- [[vercel-deployment-rules]] — deployment safety rules

---
title: Vercel Deployment Rules — BetaLine
category: concepts
tags: [deployment, vercel, git, rules, betaline]
summary: >-
  Strict rules to prevent failed deployments: git author must be fantroms@gmail.com, always commit before deploy,
  check for uncommitted changes in index.html. Vercel rejects deploys with wrong git author or missing commits.
sources: [projects/betaline]
created: 2026-04-10
updated: 2026-04-10
provenance:
  extracted: 1.0
  inferred: 0.0
  ambiguous: 0.0
---

# Vercel Deployment Rules — BetaLine

BetaLine's Vercel account is strict about git commit authorship. Violating these rules causes silent deploy failures.

## The Rules

### ✅ BEFORE ANY EDITS

```bash
git status              # Any uncommitted changes in index.html?
git log --oneline -5    # Check recent commits
git config user.email   # Must be fantroms@gmail.com
```

If `index.html` has uncommitted changes, **investigate first** — understand what it is before editing further.

### ✅ GIT CONFIG MUST BE CORRECT

```bash
git config user.email    # Check current
# Must return: fantroms@gmail.com

# If wrong, fix it:
git config user.email "fantroms@gmail.com"
git config user.name "sergeyramas"
```

**Why:** Vercel checks the commit author's email. If it's `user@MacBook-Pro-user.local` or similar, Vercel blocks the deploy.

### ✅ ALWAYS COMMIT BEFORE DEPLOY

```bash
# Make changes:
vim index.html

# Commit:
git add index.html
git commit -m "Description of what changed"

# Deploy:
npx vercel --prod
```

**Why:** `npx vercel --prod` deploys the *current HEAD commit* to production. Uncommitted changes are ignored and lost.

## Common Failure Modes

| Symptom | Root Cause | Fix |
|---|---|---|
| Deploy says "up to date" but site unchanged | Changes committed but wrong git author | Fix git config, create a new commit with correct author |
| Vercel shows "deployment failed" | Commit has wrong author email | Check git log, amend or create new commit with correct author |
| Site went live but code isn't there | Changes not committed | `git add index.html && git commit && npx vercel --prod` |
| "Already up to date" after editing | Forgot to commit | `git commit -am "message" && npx vercel --prod` |

## Recovery

### If Deploy Fails

1. Check what broke:
```bash
git log --oneline -5     # Last few commits
git config user.email    # Current author
```

2. If git author is wrong, fix it:
```bash
git config user.email "fantroms@gmail.com"
git config user.name "sergeyramas"
```

3. Create new commit with correct author:
```bash
git commit --allow-empty -m "Fix: re-deploy with correct author"
npx vercel --prod
```

### If index.html Got Corrupted or Lost

Recovery from Claude Code file-history:
```bash
ls ~/.claude/file-history/
# Find the backup
git show HEAD~1:index.html > index_backup.html  # or grep git history
cp index_backup.html index.html
git add index.html
git commit -m "Recover index.html from backup"
npx vercel --prod
```

Or restore from specific git commit:
```bash
git show COMMIT_HASH:index.html > index.html
git add index.html
git commit -m "Restore index.html to [COMMIT_HASH]"
npx vercel --prod
```

## Why These Rules Exist

BetaLine has had two major incidents:

1. **March 2026**: External tool overwrote `index.html` (8547 → 4463 lines). Lost work. **Root:** no single source of truth.
   - **Solution:** [[single-file-index-architecture]] — all edits go to index.html only.

2. **Multiple deploy failures**: Wrong git author or uncommitted changes.
   - **Solution:** Check git config before every deploy, commit before deploy.

These rules are **not bureaucracy** — they're learned from lost work.

## Speed Insights Edge Case

**Note on Speed Insights script:**

❌ WRONG:
```html
<script src="/_vercel/speed-insights/script.js"></script>
```

✅ CORRECT:
```html
<script defer src="https://cdn.jsdelivr.net/npm/@vercel/speed-insights@1.3.1/dist/index.js"></script>
```

When the Vercel path changed, site loaded blank. The CDN-served version is reliable.

## Related

- [[single-file-index-architecture]] — why index.html is the only file
- [[betaline]] — main project page

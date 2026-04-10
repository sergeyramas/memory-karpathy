---
title: Cron Double Logging
category: concepts
tags: [devops, python, logging, cron]
sources: [projects/ebay-automation]
summary: >-
  Python scripts that write to a log file AND print to stdout get double entries when cron redirects stdout to the same file.
provenance:
  extracted: 0.8
  inferred: 0.2
  ambiguous: 0.0
created: 2026-04-10
updated: 2026-04-10
---

# Cron Double Logging

A common pattern in Python cron scripts that causes every log line to appear twice.

## The Bug

Script has a `log()` function that does both:

```python
def log(msg):
    line = f"[{timestamp}] {msg}"
    print(line)                              # → stdout
    with open(LOG_PATH, "a") as f:
        f.write(line + "\n")                 # → file
```

Cron entry redirects stdout to the same file:

```
*/10 * * * * python3 script.py >> /path/to/script.log 2>&1
```

Result: `print()` → stdout → cron `>>` → script.log, AND `f.write()` → script.log. **Two copies of every line.** ^[extracted]

### Variant: Python logging module

```python
logging.basicConfig(handlers=[
    logging.FileHandler("bot.log"),     # → file
    logging.StreamHandler(),            # → stdout → cron >> → same file
])
```

## Fix

Pick one mechanism. Either:

1. **Script manages its own log file** — remove `print(line)` from `log()`, keep `file.write()`. Cron redirects to `/dev/null`.
2. **Cron manages the log file** — script only uses `print()`. Cron does `>> script.log 2>&1`.
3. **Python logging** — use only `FileHandler`, no `StreamHandler`. Cron redirects to `/dev/null`.

## Related

- [[projects/ebay-automation/ebay-automation]]

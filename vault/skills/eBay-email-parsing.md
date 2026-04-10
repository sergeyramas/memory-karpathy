---
title: eBay Email Parsing (IMAP)
aliases: [IMAP email sync, email parsing]
tags: [skill, python, imap, email, ebay, automation]
summary: Паттерн парсинга email от DHM/CPAPX через IMAP (не OAuth). Критические баги v6.0: null byte в regex, triple inbox.select.
sources:
  - "~/.claude/projects/-Users-user-Antigraviti-Ebay/52fb9534-f5c9-4de0-aed0-5c0c34736e03.jsonl"
  - "memory/project_ebay_system.md"
created: 2026-04-09
updated: 2026-04-09
provenance: extracted
---

# eBay Email Parsing (IMAP)

Два скрипта синхронизируют email-уведомления от поставщиков с Google Sheets.

## Известные баги (исправлены в v6.0)

### Баг 1: Null byte в regex (purchase_email_sync.py)
```python
# СЛОМАНО:
price_pattern = re.compile(r'\$[\d,]+\.\d{2}\0')  # \0 вместо \n

# ИСПРАВЛЕНО:
price_pattern = re.compile(r'\$[\d,]+\.\d{2}')
```
**Последствие:** Цены **никогда** не парсились. Колонки I/J/K оставались пустыми.

### Баг 2: Triple inbox.select (tracking_email_sync.py)
```python
# СЛОМАНО: три вызова mail.select("inbox") перезаписывали "All Mail"
mail.select("All Mail")
mail.select("inbox")  # ← перезаписывал предыдущий
```
**Последствие:** Трекинги из "All Mail" не читались.

### Баг 3: OAuth с протухшим токеном
`gmail_track_sync.py` требовал OAuth-токен, который истекал → крон падал молча.
**Решение:** Замена на IMAP App Password (стабильный).

## Паттерн IMAP

```python
import imaplib, email

mail = imaplib.IMAP4_SSL('imap.gmail.com')
mail.login(EMAIL, APP_PASSWORD)
mail.select('"[Gmail]/All Mail"')  # читать все, не только Inbox

typ, msgs = mail.search(None, 'UNSEEN')
for num in msgs[0].split():
    typ, data = mail.fetch(num, '(RFC822)')
    # parse with email.message_from_bytes(data[0][1])
```

## Конфиг

```
Email: fantroms@gmail.com
Auth: IMAP App Password (не OAuth)
Mailbox для трекингов: "[Gmail]/All Mail"
Cron purchase: */10 * * * *
Cron tracking: 7,27,47 * * * *
```

## Related

- [[projects/ebay-automation/ebay-automation]]
- [[skills/Google-Sheets-API]]

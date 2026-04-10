---
title: Knowledge Base Index
updated: 2026-04-10
---

# Knowledge Base Index

| Article | Summary | Source | Updated |
|---------|---------|--------|---------|
| [[entities/Sergey-Romashchenko]] | Владелец eBay-бизнеса и Betaline AI. Русскоязычный, цель — полная автоматизация. | memory/user_profile.md | 2026-04-09 |
| [[entities/ClaudeClaw]] | Персональный AI-агент Сергея. Плагин claudeclaw, имя Claw 🪶. | ClaudeClaw/memory | 2026-04-09 |
| [[projects/ebay-automation/ebay-automation]] | eBay dropshipping автоматизация. GE1/PE12, DHM/CPAPX, VPS, 16 Python cron-скриптов. | memory + audit | 2026-04-10 |
| [[projects/betaline/betaline]] | AI лендинг + Telegram-бот @BetalineAI_bot. Pure HTML/CSS/JS, Vercel, strict deployment rules. | CLAUDE.md + audit | 2026-04-10 |
| [[projects/betaline/concepts/single-file-index-architecture]] | Вся страница в одном index.html (8500+ строк). Блоки — архив. Предотвращает случайные перезаписи. | CLAUDE.md | 2026-04-10 |
| [[projects/betaline/concepts/vercel-deployment-rules]] | Strict git config (fantroms@gmail.com), всегда коммитить перед деплоем. Vercel блокирует с неправильным автором. | CLAUDE.md | 2026-04-10 |
| [[projects/betaline/references/block-structure]] | 17 секций лендинга: navbar, hero, problems, solutions, examples, cases, pricing, quiz, demo, FAQ, гарантии, footer. | CLAUDE.md | 2026-04-10 |
| [[concepts/Karpathy-LLM-Wiki]] | Паттерн автоматической wiki через LLM. Без RAG, 14 скиллов, установлено 2026-04-09. | video + install | 2026-04-09 |
| [[skills/eBay-email-parsing]] | IMAP-парсинг email DHM/CPAPX. Два исправленных бага v6.0. | eBay JSONL | 2026-04-09 |
| [[skills/Claude-file-history-recovery]] | Восстановление файлов из Claude Code file-history. Реальный случай Betaline. | Betaline JSONL | 2026-04-09 |
| [[concepts/SKU-ZIP-collision]] | 5-digit SKUs match ZIP code format, breaking email parser and checkout guard simultaneously. | eBay audit 04-10 | 2026-04-10 |
| [[concepts/purchase-pipeline-silent-failures]] | Scripts run on schedule with no errors but produce zero output. Only detectable via data audit. | eBay audit 04-10 | 2026-04-10 |
| [[concepts/purchase-bot-race-condition]] | Double purchase from check-then-act race. Fixed with .lock + sheet pre-mark. | eBay audit 04-09 | 2026-04-10 |
| [[concepts/cron-double-logging]] | print() + file.write() + cron >> same file = double log lines. | eBay audit 04-10 | 2026-04-10 |

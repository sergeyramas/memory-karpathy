---
title: eBay Automation Project
aliases: [ebay, dropshipping, GE1, PE12]
tags: [project, ebay, automation, python, dropshipping]
summary: Автоматизированный eBay-дропшиппинг медицинского оборудования (CPAP). Два аккаунта GE1/PE12, поставщики DHM и CPAPX, VPS с 10+ Python-скриптами.
sources:
  - "memory/project_ebay_system.md"
  - "~/.claude/projects/-Users-user-Antigraviti-Ebay/*.jsonl"
created: 2026-04-09
updated: 2026-04-10
provenance: extracted
---

# eBay Automation Project

Dropshipping-система продажи медицинского оборудования (CPAP-аппараты, аксессуары) через eBay.

## Аккаунты и поставщики

| Аккаунт | Статус | Поставщик |
|---------|--------|-----------|
| GE1 | legacy | DHM (DirectHomeMedical via Shopify), CPAPX |
| PE12 | main | DHM (DirectHomeMedical via Shopify), CPAPX |

## Инфраструктура

- **VPS:** 193.28.186.23 — `ssh -i ~/.ssh/antigravity_agent root@193.28.186.23`
- **Путь:** `/root/.openclaw/workspace/ebay_automation/`
- **БД:** SQLite `ebay_orders.db`
- **Source of Truth:** Google Sheets (вкладки GE1, PE12, SKU_CATALOG)
- **Email:** fantroms@gmail.com (IMAP App Password с v4.0+)
- **Telegram Bot:** управление, CVV-ввод, оповещения
- **Прокси:** Webshare — для Playwright checkout
- **Playwright:** автоматический чекаут на Shopify (DHM)

## Колонки таблицы (A–W)

| Колонка | Название | Описание |
|---------|----------|----------|
| A | Ship by | Дедлайн отправки |
| B | Sale date | Дата продажи |
| C | eBay Order ID | ID заказа eBay |
| D | Buyer/Address | Покупатель/адрес |
| E | Item | Название товара |
| F | SKU | SKU |
| G | Qty | Количество |
| H | Sell $ | **EARNINGS** (не Order Total!) |
| I | Buy Price | Цена покупки |
| J | Buy Shipping | Стоимость доставки |
| K | Buy Total | I+J |
| L | Profit | H-K |
| M | Buy Source | Источник покупки |
| N | Payment last4 | Последние 4 цифры карты |
| O | Payment Method | Метод оплаты |
| P | Supplier Order ID | ID заказа поставщику |
| Q | Order Email | Email заказа |
| R | Tracking # | Трекинг-номер |
| S | Buy Date | Дата покупки |
| T | Buy Status | Статус покупки |
| U | Ship Status | Статус доставки |
| V | eBay Item ID | ID товара eBay |
| W | Buyer ID | ID покупателя |

> ⚠️ **Критическое правило:** H (Sell $) = EARNINGS (выручка), **НЕ** Order Total.
> Order Earnings = Order Total − Sales Tax − Transaction Fees − Ad Fees

## Продакшн-скрипты (16 cron jobs, все с flock)

| Скрипт | Функция | Расписание | Статус |
|--------|---------|-----------|--------|
| `auto_purchase_bot.py` | DHM checkout с CVV через Telegram | `*/5` | OK (с guard fix) |
| `purchase_email_sync.py` v6.0 | IMAP парсинг заказов → I/J/K/M/N/O/P/Q/S/T | `*/10` | OK |
| `tracking_email_sync.py` v6.0 | IMAP парсинг треков → R/U | `7,27,47` | OK |
| `order_ingest_unified.py` | eBay API → GE1/PE12 | `*/10` | OK |
| `tracking_pipeline.py` | Sheet tracking → eBay CompleteSale | `0,10,20,30,40,50` | OK |
| `db_sync.py` | Sheet → локальная SQLite | `5,15,25,35,45,55` | OK |
| `ebay_notes_sync_unified.py` | supplier_id → eBay private notes | `15,45` | OK |
| `manual_reconcile_worker.py` | GE1/PE12 ручная сверка | `9,39` / `13,43` | OK |
| `supplier_stock_monitor.py` | DHM stock check | `7,37` | OK |
| `price_stock_monitor.py` | SKU_CATALOG → eBay price/stock | `0 */2h` | OK (fixed 04-10) |
| `table_auditor.py` | K=I+J, L=H-K, autofixes | `0 */4h` | OK |
| `delivery_reconcile_unified.py` | Статус доставки | `17 */2h` | OK |
| `tracking_deadline_beacon.py` | Алерт дедлайнов | `5:00-7:00 x5` | OK |
| `finalize_purchase_order.py` | Post-checkout → sheet write | (from bot) | OK (fixed 04-09) |
| `monitor_on_the_way.py` | Gmail "on the way" alerts | `17 */hr` | **BROKEN** (OAuth expired) |

### SQLite базы
- `ebay_orders.db` — заказы из eBay API
- `purchase_sync.db` — парсированные purchase emails (applied=0/1/2)
- `tracking_sync.db` — парсированные tracking emails (synced=0/1/2)
- `mail_purchases.db` — legacy

## Аудит (2026-04-10)

16 cron-скриптов. purchase_sync.db: 297 matched, 77 stale. tracking_sync.db: 406 synced, 166 stale.

## Исправленные баги

### 2026-04-09 (v6.0 deploy + emergency fixes)
- ✅ `purchase_email_sync.py`: null byte `\0` в regex → цены никогда не парсились
- ✅ `tracking_email_sync.py`: triple `mail.select("inbox")` перезаписывал All Mail
- ✅ `finalize_purchase_order.py`: искал column B (Date) вместо C (eBay Order ID) → **ни разу не сработал**
- ✅ `finalize_purchase_order.py`: не поддерживал PE12 → добавлен fallback + PE12 credentials
- ✅ `purchase_email_sync.py`: [[concepts/SKU-ZIP-collision|ZIP парсер матчил 5-digit SKU как ZIP]] → добавлен `_known_skus`
- ✅ `auto_purchase_bot.py`: [[concepts/purchase-bot-race-condition|race condition → double purchase]] → .lock файлы + pre-mark
- ✅ `auto_purchase_bot.py`: не было в cron → добавлен `*/5` с flock
- ✅ SKU guard слишком строгий (37310 не отображается на DHM checkout) → URL slug fallback

### 2026-04-10 (audit + cleanup)
- ✅ Двойные строки во всех логах → [[concepts/cron-double-logging|убран print() из log() в 4 скриптах + StreamHandler из бота]]
- ✅ `price_stock_monitor.py`: SKU_CATALOG колонки не совпадали с кодом → маппинг исправлен
- ✅ `price_stock_monitor.py`: запятая в числах (`11,00`) → robust float parsing
- ✅ 358 stale purchase_sync записей → reconciled + marked stale
- ✅ 166 stale tracking_sync записей → marked stale

## Оставшиеся задачи

- [ ] `monitor_on_the_way.py`: Gmail OAuth token expired (нужна ручная re-auth)
- [ ] CPAPX checkout не автоматизирован (2 заказа ждут)
- [ ] 19 SKU без supplier URL в SKU_CATALOG (пропускаются каждый цикл)
- [ ] Проверить корректность колонки H (Order Total vs Earnings)
- [ ] Нет тестов, нет CI/CD

## Документация

- [[projects/ebay-automation/CPAPX-buying-playbook]]
- [[projects/ebay-automation/CPAPX-postbuy-sop]]
- [[skills/eBay-email-parsing]]

## Паттерны и баги

- [[concepts/SKU-ZIP-collision]] — 5-digit SKU = ZIP code collision
- [[concepts/purchase-pipeline-silent-failures]] — scripts run but produce zero output
- [[concepts/purchase-bot-race-condition]] — double purchase race condition + fix
- [[concepts/cron-double-logging]] — print() + file.write() + cron >> = 2x log lines

## Related

- [[entities/Sergey-Romashchenko]]
- [[entities/DHM-DirectHomeMedical]]
- [[entities/CPAPX]]
- [[concepts/IMAP-email-parsing]]

# Мониторинги — матрица (MSK)

_Обновлено: 8 марта 26_

## Легенда
- **Категория**: eBay / Infra / CRM / Notifications / Memory
- **Частота**: как часто запускается
- **Время (UTC → MSK)**: расписание cron и эквивалент по Москве (UTC+3)

## Активные мониторинги

| Мониторинг | Категория | Частота | Время (UTC → MSK) | Команда / Скрипт | Лог |
|---|---|---:|---|---|---|
| CRM healthcheck | CRM | каждые 5 мин | `*/5 * * * *` → каждые 5 мин MSK | `/root/.openclaw/workspace/projects/BetalineAI/scripts/crm_healthcheck.sh` | (внутри скрипта) |
| Service monitor (авторестарт) | Infra | каждые 5 мин | `*/5 * * * *` → каждые 5 мин MSK | `/root/ramos/scripts/service_monitor.py` | `/root/ramos/scripts/service_monitor.log` |
| eBay: monitor_new_orders | eBay | 2 раза/час | `*/30 * * * *` → :00/:30 MSK | `scripts/monitor_new_orders.py` | `ebay_automation/logs/monitor_new_orders.log` |
| eBay: monitor_new_messages | eBay | 2 раза/час | `2,32 * * * *` → :05/:35 MSK | `scripts/monitor_new_messages.py` | `ebay_automation/logs/monitor_new_messages.log` |
| eBay: supplier_stock_monitor | eBay | 2 раза/час | `7,37 * * * *` → :10/:40 MSK | `scripts/supplier_stock_monitor.py` | `ebay_automation/logs/stock_monitor.log` |
| eBay: tracking_pipeline | eBay | 2 раза/час | `12,42 * * * *` → :15/:45 MSK | `scripts/tracking_pipeline.py` | `ebay_automation/logs/tracking_pipeline.log` |
| eBay: monitor_on_the_way | eBay | 1 раз/час | `17 * * * *` → :20 каждого часа MSK | `scripts/monitor_on_the_way.py` | `ebay_automation/logs/monitor_on_the_way.log` |
| eBay: delivery_followup | eBay | 2 раза/час | `27,57 * * * *` → :30/:00 MSK | `scripts/delivery_followup_pipeline.py` | `ebay_automation/logs/delivery_followup.log` |
| eBay: email_pool_topup | eBay | 2 раза/час | `5,35 * * * *` → :08/:38 MSK | `scripts/email_pool_topup.py` | `ebay_automation/logs/email_pool_topup.log` |
| eBay: gmail_track_sync | eBay | 2 раза/час | `15,45 * * * *` → :18/:48 MSK | `scripts/gmail_track_sync.py` | `ebay_automation/logs/gmail_track_sync.log` |
| eBay: auto_refill_email_pool | eBay | каждые 15 мин | `*/15 * * * *` → каждые 15 мин MSK | `scripts/auto_refill_email_pool.py` | `ebay_automation/logs/email_pool_autorefill.log` |
| CLI reminder | Notifications | каждые 3 часа | `0 */3 * * *` → 03:00/06:00/... MSK | `scripts/cli_playbook_reminder.sh` | `logs/cli_playbook_reminder.log` |
| Daily journal rollup | Memory | 1 раз/день | `0 21 * * *` UTC → **00:00 MSK** | `scripts/nightly_obsidian_rollup.py` | `logs/nightly_obsidian_rollup.log` |
| Topic cleanup (web bridge) | Infra | раз в 2 дня | `0 3 */2 * *` UTC → 06:00 MSK | `projects/BetalineAI/web_bridge/cleanup_topics.py` | `projects/BetalineAI/web_bridge/cleanup_topics.log` |

## Разделение по категориям

### eBay
- Мониторинг заказов, сообщений, стоков, трекингов, доставок
- Поддержка email-пула и синхронизации Gmail треков
- Почти все задачи защищены `flock` lock-файлами

### CRM / Infra
- `crm_healthcheck.sh` (доступность CRM контуров)
- `service_monitor.py` (проверка и автоподъём сервисов)
- `cleanup_topics.py` (санитарный cleanup web bridge)

### Память / Отчётность
- `nightly_obsidian_rollup.py` в 00:00 MSK — закрытие дня в дневнике

## Что добавить дальше (рекомендовано)
1. Добавить колонку **SLA / критичность** (P1/P2/P3)
2. Сделать файл `20_Bots/Monitoring-Runbook.md` с инструкциями «что делать при падении»
3. Сделать weekly health snapshot по воскресеньям (MSK)

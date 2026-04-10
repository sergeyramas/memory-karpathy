# Память Карпаты — Личная База Знаний

**Репозиторий:** https://github.com/sergeyramas/memory-karpathy
**Локальная папка:** `/Users/user/Antigraviti/Memory/`
**Vault (Obsidian):** `/Users/user/Obsidian Vault/obsidian-ramos/`
**Обновлено:** 2026-04-10

---

## Что это?

Система автоматической памяти для AI-агентов, вдохновлённая паттерном Андрея Карпаты.

Каждый разговор с Claude Code автоматически записывается → компилируется в базу знаний.
Без RAG, без embeddings — только структурированный markdown и LLM-компилятор.

```
Разговор с Claude
      ↓
session-end hook → flush.py извлекает знания
      ↓
daily/YYYY-MM-DD.md (ежедневный лог)
      ↓
compile.py (после 18:00) → статьи в vault/
      ↓
Следующая сессия — знания доступны агенту
```

---

## Где лежат файлы

| Что | Путь |
|-----|------|
| Главный репо | `/Users/user/Antigraviti/Memory/` |
| Obsidian vault | `/Users/user/Obsidian Vault/obsidian-ramos/` |
| Compiler (хуки) | `/Users/user/.claude-memory-compiler/` |
| Skills (навыки) | `/Users/user/.claude/skills/` → symlinks |
| Wiki config | `~/.obsidian-wiki/config` |
| Claude settings | `~/.claude/settings.json` |

### Ebay проект
| Файл | Путь |
|------|------|
| AGENTS.md | `/Users/user/Antigraviti/Ebay/AGENTS.md` |
| wiki/ symlink | `/Users/user/Antigraviti/Ebay/wiki` → vault |

---

## Структура репо

```
Memory/
├── README.md              — инструкция (RU/EN) для человека и агента
├── ARCHITECTURE.md        — полная архитектура системы с диаграммами
├── MEMORY_KARPATHY.md     — этот файл (обзор для Google Drive)
├── setup.sh               — развёртывание с нуля (одна команда)
│
├── compiler/              — движок памяти
│   ├── hooks/             — session-start, session-end, pre-compact
│   └── scripts/           — compile, flush, query, lint
│
├── skills/                — 14 навыков для работы с вики
│   ├── wiki-update/       — синхронизация проекта → vault
│   ├── wiki-query/        — запросы к базе знаний
│   ├── wiki-lint/         — проверка здоровья вики
│   └── ...
│
└── vault/                 — снапшот базы знаний
    ├── index.md           — мастер-индекс (механизм поиска)
    ├── concepts/          — атомарные концепты (баги, паттерны)
    ├── entities/          — люди, инструменты
    ├── skills/            — переиспользуемые паттерны
    └── projects/          — per-project документация
```

---

## Навыки (Slash Commands)

| Команда | Назначение |
|---------|-----------|
| `/wiki-update` | Синхронизировать текущий проект → vault |
| `/wiki-query "вопрос"` | Задать вопрос базе знаний |
| `/wiki-lint` | Проверить здоровье вики |
| `/wiki-status` | Что изменилось с последней синхронизации |
| `/wiki-setup` | Инициализировать новый vault |
| `/wiki-export` | Экспорт в JSON/GraphML |
| `/data-ingest` | Загрузить внешний документ в вики |
| `/claude-history-ingest` | Загрузить историю разговоров Claude |

---

## Текущая база знаний (vault snapshot 2026-04-10)

### Концепты
- `SKU-ZIP-collision` — 5-digit SKU совпадают с ZIP-кодами → ломают email-парсер
- `purchase-bot-race-condition` — двойные покупки от гонки + fix (.lock + pre-mark)
- `cron-double-logging` — print() + file.write() + cron >> = двойные строки в логах
- `purchase-pipeline-silent-failures` — скрипты запускаются, но дают нулевой output
- `Karpathy-LLM-Wiki` — паттерн персональной вики через LLM

### Проекты
- `ebay-automation` — eBay дропшиппинг. GE1/PE12, DHM/CPAPX, 16 cron-скриптов
- `betaline` — AI лендинг + Telegram-бот. Pure HTML, Vercel
- `vps-ops` — инфраструктура VPS 193.28.186.23

### Сущности
- `Sergey-Romashchenko` — владелец (Chef)
- `ClaudeClaw` — персональный AI-агент

### Навыки
- `eBay-email-parsing` — IMAP-парсинг DHM/CPAPX emails
- `Claude-file-history-recovery` — восстановление файлов из истории Claude

---

## Развёртывание на новой машине

```bash
git clone https://github.com/sergeyramas/memory-karpathy.git
cd memory-karpathy
./setup.sh
```

Setup:
1. Создаёт `~/.obsidian-wiki/config`
2. Устанавливает хуки в `~/.claude/settings.json`
3. Создаёт symlinks навыков в `~/.claude/skills/`
4. Устанавливает Python-окружение

---

## Как подключить wiki к новому проекту

```bash
cd ~/my-project
ln -s "/Users/user/Obsidian Vault/obsidian-ramos" ./wiki
```

Добавить в проект `AGENTS.md`:
```
wiki_path: ./wiki
Читай ./wiki/index.md перед началом работы.
```

На VPS:
```bash
ln -s /root/obsidian-ramos ./wiki
```

---

## Стоимость

| Операция | Стоимость |
|----------|-----------|
| Flush (per session) | ~$0.02–0.05 |
| Compile daily log | ~$0.45–0.65 |
| Query | ~$0.15–0.25 |
| Lint (structural) | Бесплатно |

---
title: Karpathy LLM Wiki Pattern
aliases: [LLM Wiki, Karpathy method, llm-wiki]
tags: [concept, ai, knowledge-management, memory, obsidian, claude-code]
summary: Паттерн от Андрея Карпати — использовать LLM для автоматического ведения wiki из markdown-файлов. Вместо RAG — предварительная компиляция знаний в статьи с cross-links.
sources:
  - "gist.github.com/karpathy/442a6bf555914893e9891c11519de94f"
  - "github.com/Ar9av/obsidian-wiki"
  - "github.com/coleam00/claude-memory-compiler"
created: 2026-04-09
updated: 2026-04-09
provenance: extracted
---

# Karpathy LLM Wiki Pattern

Система долговременной памяти для AI-агентов без векторных баз данных.

## Ключевая идея

Вместо RAG (поиск по вектору в момент запроса) — **предварительная компиляция** знаний в структурированные markdown-статьи. LLM читает `index.md` и выбирает нужные статьи.

> "The tedious part of maintaining a knowledge base is not the reading or the thinking — it's the bookkeeping."
> — Andrej Karpathy

## Трёхслойная архитектура

| Слой | Что | Кто владеет |
|------|-----|-------------|
| Raw Sources | Исходники (разговоры, статьи, документы) | Человек |
| Wiki | Скомпилированные markdown-статьи с [[wikilinks]] | LLM |
| Schema | CLAUDE.md / AGENTS.md — правила компиляции | Совместно |

## Почему это работает (без RAG)

При 50–500 статьях LLM, читающий `index.md`, умнее cosine similarity:
- Понимает _что ты на самом деле спрашиваешь_
- Строит синтез, а не просто находит похожий текст
- RAG нужен только от ~2000+ статей

## Наша установка (2026-04-09)

### obsidian-wiki framework
- Репо: `~/.obsidian-wiki-repo/`
- 14 скиллов в `~/.claude/skills/`
- Vault: `/Users/user/obsidian-ramos/`

### claude-memory-compiler
- Репо: `~/.claude-memory-compiler/`
- Автоматически захватывает каждую сессию через hooks
- Компилирует в `~/.claude-memory-compiler/knowledge/`

### Hooks (в `~/.claude/settings.json`)
```
SessionStart  → инжектирует knowledge/index.md в контекст
SessionEnd    → сохраняет знания из сессии в daily/YYYY-MM-DD.md
PreCompact    → сохраняет перед авто-сжатием контекста
```

## Команды

| Команда | Действие |
|---------|---------|
| `/wiki-ingest` | Добавить документы в wiki |
| `/wiki-query` | Спросить что-то из wiki |
| `/wiki-update` | Синхронизировать текущий проект |
| `/wiki-status` | Статистика wiki |
| `/wiki-lint` | Проверка здоровья |
| `/claude-history-ingest` | Импортировать историю сессий |

## Related

- [[entities/ClaudeClaw]]
- [[entities/Sergey-Romashchenko]]
